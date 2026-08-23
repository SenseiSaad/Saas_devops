output "vpc_id" {
  value = module.networking.vpc_id
}

output "public_subnet_ids" {
  value = module.networking.public_subnet_ids
}

output "app_subnet_ids" {
  value = module.networking.app_subnet_ids
}

output "db_subnet_ids" {
  value = module.networking.db_subnet_ids
}

output "nat_gateway_public_ip" {
  value = module.networking.nat_gateway_public_ip
}

output "ecr_repository_url" {
  value = module.ecr.repository_url
}

output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

output "ecs_cluster_name" {
  value = module.ecs.cluster_name
}

output "ecs_service_name" {
  value = module.ecs.service_name
}

output "rds_endpoint" {
  value = module.rds.endpoint
}

output "cloudfront_domain_name" {
  value = module.frontend.cloudfront_domain_name
}

output "frontend_bucket_name" {
  value = module.frontend.bucket_name
}

output "github_actions_role_arn" {
  value = module.iam.github_actions_role_arn
}

output "github_oidc_provider_arn" {
  value = module.iam.github_oidc_provider_arn
}

output "sns_topic_arn" {
  value = module.monitoring.sns_topic_arn
}

output "alarm_names" {
  value = module.monitoring.alarm_names
}
