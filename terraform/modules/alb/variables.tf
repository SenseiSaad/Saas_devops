variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "security_group_id" {
  description = "ALB security group"
  type        = string
}

variable "container_port" {
  description = "Port the Django container listens on"
  type        = number
  default     = 8000
}

variable "health_check_path" {
  type    = string
  default = "/health"
}

variable "certificate_arn" {
  description = "ACM cert ARN for HTTPS listener. Empty = HTTP only."
  type        = string
  default     = ""
}
