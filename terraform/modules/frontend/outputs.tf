output "bucket_name" {
  description = "Name of the static site bucket"
  value       = aws_s3_bucket.this.bucket
}

output "bucket_arn" {
  description = "ARN of the static site bucket"
  value       = aws_s3_bucket.this.arn
}

output "bucket_domain_name" {
  description = "Regional bucket domain"
  value       = aws_s3_bucket.this.bucket_regional_domain_name
}

output "cloudfront_domain_name" {
  description = "CloudFront default distribution domain"
  value       = aws_cloudfront_distribution.this.domain_name
}

output "cloudfront_id" {
  description = "CloudFront distribution ID"
  value       = aws_cloudfront_distribution.this.id
}

output "cloudfront_arn" {
  description = "CloudFront distribution ARN"
  value       = aws_cloudfront_distribution.this.arn
}
