variable "aws_region" {
  description = "AWS region to deploy the infrastructure into"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Used to prefix resource names and tags"
  type        = string
  default     = "saas-task-platform"
}

variable "environment" {
  description = "Deployment environment (dev, staging, prod)"
  type        = string
  default     = "dev"
}
