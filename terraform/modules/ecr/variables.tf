variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "image_tag_mutability" {
  description = "IMMUTABLE prevents overwriting image tags (recommended)"
  type        = string
  default     = "IMMUTABLE"
}

variable "max_image_count" {
  description = "How many images to keep with the lifecycle policy"
  type        = number
  default     = 10
}
