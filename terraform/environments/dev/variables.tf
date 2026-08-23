variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "project_name" {
  type    = string
  default = "saas-task-platform"
}

variable "environment" {
  type    = string
  default = "dev"
}

# --- Networking ---
variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "availability_zones" {
  type    = list(string)
  default = ["us-east-1a", "us-east-1b"]
}

variable "public_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "app_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "db_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.21.0/24", "10.0.22.0/24"]
}

variable "enable_nat_gateway" {
  type    = bool
  default = true
}

# --- ECS / container ---
variable "ecr_image_tag" {
  description = "Tag of the backend image in ECR"
  type        = string
  default     = "latest"
}

variable "container_port" {
  type    = number
  default = 8000
}

variable "ecs_cpu" {
  type    = number
  default = 256
}

variable "ecs_memory" {
  type    = number
  default = 512
}

variable "desired_count" {
  type    = number
  default = 1
}

variable "enable_autoscaling" {
  type    = bool
  default = true
}

variable "max_capacity" {
  description = "Max tasks for auto scaling"
  type        = number
  default     = 4
}

variable "cpu_target_value" {
  type    = number
  default = 70
}

variable "alb_request_count_per_target" {
  type    = number
  default = 100
}

variable "log_retention_in_days" {
  type    = number
  default = 7
}

# --- RDS ---
variable "db_name" {
  type    = string
  default = "taskdb"
}

variable "db_username" {
  type    = string
  default = "taskuser"
}

variable "db_instance_class" {
  type    = string
  default = "db.t3.micro"
}

variable "allocated_storage" {
  type    = number
  default = 20
}

variable "multi_az" {
  type    = bool
  default = false
}

variable "backup_retention_period" {
  type    = number
  default = 7
}

# --- Secrets ---
variable "secret_key_length" {
  type    = number
  default = 50
}

variable "db_password_length" {
  type    = number
  default = 32
}

# --- ALB / health ---
variable "health_check_path" {
  type    = string
  default = "/health"
}

# --- Frontend / DNS / ACM ---
variable "domain_name" {
  description = "Root domain. ACM + Route 53 are assumed to already exist."
  type        = string
  default     = "project.saadops.site"
}

variable "hosted_zone_id" {
  description = "Existing Route 53 hosted zone ID for the domain"
  type        = string
  default     = ""
}

variable "acm_certificate_arn" {
  description = "EXISTING ACM cert ARN (must include project.saadops.site, www, and api). Deploys in us-east-1, same as the ALB region, so one cert serves ALB + CloudFront."
  type        = string
  default     = ""
}

variable "sns_email" {
  type    = string
  default = ""
}

# --- Alarms ---
variable "cpu_threshold" {
  type    = number
  default = 80
}

variable "memory_threshold" {
  type    = number
  default = 85
}

variable "alb_5xx_threshold" {
  type    = number
  default = 10
}

variable "unhealthy_host_threshold" {
  type    = number
  default = 0
}

# --- CI/CD ---
variable "github_repo" {
  type    = string
  default = "SenseiSaad/Saas_devops"
}
