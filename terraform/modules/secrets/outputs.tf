output "secret_arn" {
  description = "ARN of the combined Django secret"
  value       = aws_secretsmanager_secret.this.arn
}

output "secret_name" {
  description = "Name of the secret"
  value       = aws_secretsmanager_secret.this.name
}

output "db_password" {
  description = "Generated DB password (feed into the RDS module)"
  value       = random_password.db_password.result
  sensitive   = true
}

output "secret_key" {
  description = "Generated Django SECRET_KEY (feed into ECS if needed)"
  value       = random_password.secret_key.result
  sensitive   = true
}
