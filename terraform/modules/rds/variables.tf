variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "db_subnet_ids" {
  description = "Private database subnet IDs for the DB subnet group"
  type        = list(string)
}

variable "db_security_group_id" {
  description = "Security group that allows 5432 from ECS"
  type        = string
}

variable "db_name" {
  description = "Database name"
  type        = string
  default     = "taskdb"
}

variable "db_username" {
  description = "Master database username"
  type        = string
  default     = "taskuser"
}

variable "db_password" {
  description = "Master database password (supply via Secrets Manager / tfvars, not committed)"
  type        = string
  sensitive   = true
}

variable "engine_version" {
  type    = string
  default = "15.4"
}

variable "instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "allocated_storage" {
  description = "Allocated storage in GB"
  type        = number
  default     = 20
}

variable "max_allocated_storage" {
  description = "Upper bound for autoscaling storage (0 disables)"
  type        = number
  default     = 100
}

variable "multi_az" {
  description = "Multi-AZ deployment. false = cheaper, no automatic DB failover"
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Days to retain automated backups (0 disables)"
  type        = number
  default     = 7
}
