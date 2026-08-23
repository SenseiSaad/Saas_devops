terraform {
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      version               = "~> 5.0"
      configuration_aliases = [aws.us_east_1]
    }
  }
}

locals {
  enabled = var.domain_name != "" && var.hosted_zone_id != ""
  # The same cert can cover apex + api + www.
  subject_names = local.enabled ? [var.domain_name, "api.${var.domain_name}", "www.${var.domain_name}"] : []
}

# Certificate for the ALB / API subdomain - MUST be in the ALB's region,
# which is the default provider region.
resource "aws_acm_certificate" "alb" {
  count                     = local.enabled ? 1 : 0
  domain_name               = var.domain_name
  subject_alternative_names = ["api.${var.domain_name}", "www.${var.domain_name}"]
  validation_method         = "DNS"

  tags = {
    Name = "${var.project_name}-${var.environment}-alb-cert"
  }
}

# Certificate for CloudFront - MUST be in us-east-1 regardless of the ALB region.
resource "aws_acm_certificate" "cloudfront" {
  count                     = local.enabled ? 1 : 0
  provider                  = aws.us_east_1
  domain_name               = var.domain_name
  subject_alternative_names = ["api.${var.domain_name}", "www.${var.domain_name}"]
  validation_method         = "DNS"

  tags = {
    Name = "${var.project_name}-${var.environment}-cf-cert"
  }
}

# DNS validation records (Route 53 is global, so the default provider is fine)
resource "aws_route53_record" "alb_validation" {
  for_each = local.enabled ? {
    for d in aws_acm_certificate.alb[0].domain_validation_options : d.domain => d
  } : {}

  zone_id = var.hosted_zone_id
  name    = each.value.name
  type    = each.value.type
  records = [each.value.record]
  ttl     = 300
}

resource "aws_route53_record" "cloudfront_validation" {
  for_each = local.enabled ? {
    for d in aws_acm_certificate.cloudfront[0].domain_validation_options : d.domain => d
  } : {}

  zone_id = var.hosted_zone_id
  name    = each.value.name
  type    = each.value.type
  records = [each.value.record]
  ttl     = 300
}

resource "aws_acm_certificate_validation" "alb" {
  count                   = local.enabled ? 1 : 0
  certificate_arn         = aws_acm_certificate.alb[0].arn
  validation_record_fqdns = [for r in aws_route53_record.alb_validation : r.fqdn]
}

resource "aws_acm_certificate_validation" "cloudfront" {
  count                   = local.enabled ? 1 : 0
  provider                = aws.us_east_1
  certificate_arn         = aws_acm_certificate.cloudfront[0].arn
  validation_record_fqdns = [for r in aws_route53_record.cloudfront_validation : r.fqdn]
}
