variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "app_subnet_ids" {
  type = list(string)
}

variable "security_group_id" {
  description = "ECS security group"
  type        = string
}

variable "execution_role_arn" {
  type = string
}

variable "task_role_arn" {
  type = string
}

variable "image" {
  description = "Full ECR image URI (repo:url)"
  type        = string
}

variable "container_name" {
  type    = string
  default = "django"
}

variable "container_port" {
  type    = number
  default = 8000
}

variable "cpu" {
  type    = number
  default = 256
}

variable "memory" {
  type    = number
  default = 512
}

variable "desired_count" {
  type    = number
  default = 1
}

variable "secret_arn" {
  description = "Secrets Manager secret ARN (JSON keys mapped to env vars)"
  type        = string
}

variable "secret_keys" {
  description = "Keys inside the secret to expose as container env vars"
  type        = list(string)
  default     = ["SECRET_KEY", "POSTGRES_USER", "POSTGRES_DB", "POSTGRES_PASSWORD"]
}

variable "container_environment" {
  description = "Non-secret container environment variables (name/value list)"
  type        = list(object({ name = string, value = string }))
  default     = []
}

variable "log_retention_in_days" {
  type    = number
  default = 7
}

variable "target_group_arn" {
  description = "ALB target group to register tasks with"
  type        = string
}

variable "health_check_grace_period" {
  type    = number
  default = 60
}

# --- Auto scaling ---
variable "enable_autoscaling" {
  description = "Register the ECS service with Application Auto Scaling"
  type        = bool
  default     = true
}

variable "max_capacity" {
  description = "Maximum number of tasks (scale-out ceiling)"
  type        = number
  default     = 4
}

variable "cpu_target_value" {
  description = "Target average CPU % that triggers scaling"
  type        = number
  default     = 70
}

variable "alb_request_count_per_target" {
  description = "Target ALB requests/min per task that triggers scaling"
  type        = number
  default     = 100
}

variable "alb_arn" {
  description = "ALB ARN (needed for the ALBRequestCountPerTarget policy)"
  type        = string
  default     = ""
}
