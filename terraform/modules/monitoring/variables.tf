variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "ecs_cluster_name" {
  type = string
}

variable "ecs_service_name" {
  type = string
}

variable "alb_arn" {
  type = string
}

variable "target_group_arn" {
  type = string
}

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

variable "sns_email" {
  description = "Optional email to notify on alarms"
  type        = string
  default     = ""
}

variable "evaluation_periods" {
  type    = number
  default = 3
}
