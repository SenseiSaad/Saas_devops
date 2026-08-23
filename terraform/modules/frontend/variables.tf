variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "acm_certificate_arn" {
  description = "ACM cert ARN for CloudFront (MUST be in us-east-1). Empty = default CloudFront cert (no custom domain)."
  type        = string
  default     = ""
}

variable "aliases" {
  description = "CNAMEs for the distribution (e.g. example.com, www.example.com)"
  type        = list(string)
  default     = []
}

variable "default_root_object" {
  type    = string
  default = "index.html"
}

variable "price_class" {
  type    = string
  default = "PriceClass_100"
}
