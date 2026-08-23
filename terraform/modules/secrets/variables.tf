variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "db_username" {
  type    = string
  default = "taskuser"
}

variable "db_name" {
  type    = string
  default = "taskdb"
}

variable "secret_key_length" {
  type    = number
  default = 50
}

variable "db_password_length" {
  type    = number
  default = 32
}

variable "recovery_window_in_days" {
  description = "0 = force-delete without recovery (faster teardown). Use 7+ for production safety."
  type        = number
  default     = 0
}
