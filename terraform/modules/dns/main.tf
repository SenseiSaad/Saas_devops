locals {
  enabled = var.domain_name != "" && var.hosted_zone_id != ""
}

# Apex + www -> CloudFront (S3 frontend)
resource "aws_route53_record" "apex" {
  count   = local.enabled && var.cloudfront_domain_name != "" ? 1 : 0
  zone_id = var.hosted_zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = var.cloudfront_domain_name
    zone_id                = "Z2FDTNDATAQYW2" # CloudFront zone ID (fixed)
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "www" {
  count   = local.enabled && var.cloudfront_domain_name != "" ? 1 : 0
  zone_id = var.hosted_zone_id
  name    = "www.${var.domain_name}"
  type    = "A"

  alias {
    name                   = var.cloudfront_domain_name
    zone_id                = "Z2FDTNDATAQYW2"
    evaluate_target_health = false
  }
}

# api.<domain> -> ALB
resource "aws_route53_record" "api" {
  count   = local.enabled && var.alb_dns_name != "" ? 1 : 0
  zone_id = var.hosted_zone_id
  name    = "api.${var.domain_name}"
  type    = "A"

  alias {
    name                   = var.alb_dns_name
    zone_id                = var.alb_zone_id
    evaluate_target_health = false
  }
}
