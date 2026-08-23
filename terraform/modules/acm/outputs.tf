output "alb_certificate_arn" {
  description = "ARN of the regional (ALB) ACM certificate, or null if disabled"
  value       = local.enabled ? aws_acm_certificate.alb[0].arn : null
}

output "cloudfront_certificate_arn" {
  description = "ARN of the us-east-1 (CloudFront) ACM certificate, or null if disabled"
  value       = local.enabled ? aws_acm_certificate.cloudfront[0].arn : null
}

output "enabled" {
  description = "Whether ACM/DNS resources were created"
  value       = local.enabled
}
