locals {
  # ECS service + cluster names (used by IAM + monitoring without a module cycle)
  ecs_cluster_name = "${var.project_name}-${var.environment}"
  ecs_service_name = "${var.project_name}-${var.environment}-service"

  backend_image = "${module.ecr.repository_url}:${var.ecr_image_tag}"

  cors_origins = compact([
    "http://localhost:3000",
    "http://${module.alb.alb_dns_name}",
    var.domain_name != "" ? "https://${var.domain_name}" : "",
    var.domain_name != "" ? "https://www.${var.domain_name}" : "",
  ])

  # Use custom aliases only when a cert is supplied (CloudFront requires a cert
  # for aliases). Region is us-east-1, so one cert serves ALB + CloudFront.
  domain_aliases   = var.domain_name != "" ? [var.domain_name, "www.${var.domain_name}"] : []
  frontend_aliases = var.acm_certificate_arn != "" ? local.domain_aliases : []
}

# ---------------------------------------------------------------------------
# Networking
# ---------------------------------------------------------------------------
module "networking" {
  source = "../../modules/networking"

  project_name        = var.project_name
  environment         = var.environment
  vpc_cidr            = var.vpc_cidr
  availability_zones  = var.availability_zones
  public_subnet_cidrs = var.public_subnet_cidrs
  app_subnet_cidrs    = var.app_subnet_cidrs
  db_subnet_cidrs     = var.db_subnet_cidrs
  enable_nat_gateway  = var.enable_nat_gateway
}

# ---------------------------------------------------------------------------
# ECR (Django backend image)
# ---------------------------------------------------------------------------
module "ecr" {
  source       = "../../modules/ecr"
  project_name = var.project_name
  environment  = var.environment
}

# ---------------------------------------------------------------------------
# Secrets Manager (generates SECRET_KEY + DB password)
# ---------------------------------------------------------------------------
module "secrets" {
  source             = "../../modules/secrets"
  project_name       = var.project_name
  environment        = var.environment
  db_username        = var.db_username
  db_name            = var.db_name
  secret_key_length  = var.secret_key_length
  db_password_length = var.db_password_length
}

# ---------------------------------------------------------------------------
# RDS (uses the generated DB password from Secrets Manager)
# ---------------------------------------------------------------------------
module "rds" {
  source                  = "../../modules/rds"
  project_name            = var.project_name
  environment             = var.environment
  db_subnet_ids           = module.networking.db_subnet_ids
  db_security_group_id    = module.networking.rds_security_group_id
  db_name                 = var.db_name
  db_username             = var.db_username
  db_password             = module.secrets.db_password
  instance_class          = var.db_instance_class
  allocated_storage       = var.allocated_storage
  multi_az                = var.multi_az
  backup_retention_period = var.backup_retention_period
}

# ---------------------------------------------------------------------------
# IAM (execution + task roles, GitHub OIDC deploy role)
# ---------------------------------------------------------------------------
module "iam" {
  source              = "../../modules/iam"
  project_name        = var.project_name
  environment         = var.environment
  aws_region          = var.aws_region
  secret_arn          = module.secrets.secret_arn
  github_repo         = var.github_repo
  ecr_repository_arn  = module.ecr.repository_arn
  frontend_bucket_arn = module.frontend.bucket_arn
  cloudfront_arn      = module.frontend.cloudfront_arn
  ecs_cluster_name    = local.ecs_cluster_name
  ecs_service_name    = local.ecs_service_name
}

# ---------------------------------------------------------------------------
# ALB
# ---------------------------------------------------------------------------
module "alb" {
  source            = "../../modules/alb"
  project_name      = var.project_name
  environment       = var.environment
  vpc_id            = module.networking.vpc_id
  public_subnet_ids = module.networking.public_subnet_ids
  security_group_id = module.networking.alb_security_group_id
  container_port    = var.container_port
  health_check_path = var.health_check_path
  certificate_arn   = var.acm_certificate_arn
}

# ---------------------------------------------------------------------------
# ECS Fargate (Django / Gunicorn)
# ---------------------------------------------------------------------------
module "ecs" {
  source                = "../../modules/ecs"
  project_name          = var.project_name
  environment           = var.environment
  aws_region            = var.aws_region
  app_subnet_ids        = module.networking.app_subnet_ids
  security_group_id     = module.networking.ecs_security_group_id
  execution_role_arn    = module.iam.execution_role_arn
  task_role_arn         = module.iam.task_role_arn
  image                 = local.backend_image
  container_port        = var.container_port
  cpu                   = var.ecs_cpu
  memory                = var.ecs_memory
  desired_count         = var.desired_count
  secret_arn            = module.secrets.secret_arn
  log_retention_in_days = var.log_retention_in_days
  target_group_arn      = module.alb.target_group_arn
  alb_arn               = module.alb.alb_arn

  enable_autoscaling           = var.enable_autoscaling
  max_capacity                 = var.max_capacity
  cpu_target_value             = var.cpu_target_value
  alb_request_count_per_target = var.alb_request_count_per_target

  container_environment = [
    { name = "DEBUG", value = "false" },
    { name = "ALLOWED_HOSTS", value = "*" },
    { name = "POSTGRES_HOST", value = module.rds.endpoint },
    { name = "POSTGRES_PORT", value = tostring(module.rds.port) },
    { name = "CORS_ALLOWED_ORIGINS", value = join(",", local.cors_origins) },
  ]
}

# ---------------------------------------------------------------------------
# Frontend (S3 + CloudFront)
# ---------------------------------------------------------------------------
module "frontend" {
  source              = "../../modules/frontend"
  project_name        = var.project_name
  environment         = var.environment
  acm_certificate_arn = var.acm_certificate_arn
  aliases             = local.frontend_aliases
}

# ---------------------------------------------------------------------------
# Route 53 DNS (uses the existing hosted zone + ACM cert)
# ---------------------------------------------------------------------------
module "dns" {
  source                 = "../../modules/dns"
  project_name           = var.project_name
  environment            = var.environment
  domain_name            = var.domain_name
  hosted_zone_id         = var.hosted_zone_id
  cloudfront_domain_name = module.frontend.cloudfront_domain_name
  alb_dns_name           = module.alb.alb_dns_name
  alb_zone_id            = module.alb.alb_zone_id
}

# ---------------------------------------------------------------------------
# Monitoring (CloudWatch alarms + SNS)
# ---------------------------------------------------------------------------
module "monitoring" {
  source                   = "../../modules/monitoring"
  project_name             = var.project_name
  environment              = var.environment
  ecs_cluster_name         = local.ecs_cluster_name
  ecs_service_name         = local.ecs_service_name
  alb_arn                  = module.alb.alb_arn
  target_group_arn         = module.alb.target_group_arn
  cpu_threshold            = var.cpu_threshold
  memory_threshold         = var.memory_threshold
  alb_5xx_threshold        = var.alb_5xx_threshold
  unhealthy_host_threshold = var.unhealthy_host_threshold
  sns_email                = var.sns_email
}
