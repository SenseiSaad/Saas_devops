variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "domain_name" {
  type    = string
  default = ""
}

variable "hosted_zone_id" {
  type    = string
  default = ""
}

variable "cloudfront_domain_name" {
  description = "CloudFront distribution domain for the apex/www alias"
  type        = string
  default     = ""
}

variable "alb_dns_name" {
  description = "ALB DNS name for the api subdomain alias"
  type        = string
  default     = ""
}

variable "alb_zone_id" {
  description = "ALB canonical hosted zone ID for the alias"
  type        = string
  default     = ""
}

variable "acm_certificate_arn" {
  description = "Certificate ARN for the alias records"
  type        = string
  default     = ""
}
