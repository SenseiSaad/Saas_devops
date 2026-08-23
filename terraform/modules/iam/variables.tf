variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "secret_arn" {
  description = "Secret the ECS execution role may read"
  type        = string
}

variable "github_repo" {
  description = "owner/repo for GitHub OIDC trust (e.g. SenseiSaad/Saas_devops)"
  type        = string
  default     = "SenseiSaad/Saas_devops"
}

# ARNs the GitHub Actions deploy role needs (passed from other modules)
variable "ecr_repository_arn" {
  type    = string
  default = ""
}

variable "frontend_bucket_arn" {
  type    = string
  default = ""
}

variable "cloudfront_arn" {
  type    = string
  default = ""
}

variable "ecs_cluster_name" {
  description = "ECS cluster name (used to build deploy-role ARN, avoids a module cycle)"
  type        = string
  default     = ""
}

variable "ecs_service_name" {
  description = "ECS service name (used to build deploy-role ARN)"
  type        = string
  default     = ""
}
