resource "random_password" "secret_key" {
  length  = var.secret_key_length
  special = false
}

resource "random_password" "db_password" {
  length           = var.db_password_length
  special          = true
  override_special = "!#$%&*()-_=+"
}

# Single combined secret. The ECS task definition maps each JSON key to a
# container environment variable of the same name.
resource "aws_secretsmanager_secret" "this" {
  name                    = "${var.project_name}-${var.environment}-django"
  recovery_window_in_days = var.recovery_window_in_days

  tags = {
    Name = "${var.project_name}-${var.environment}-django-secret"
  }
}

resource "aws_secretsmanager_secret_version" "this" {
  secret_id = aws_secretsmanager_secret.this.id

  secret_string = jsonencode({
    SECRET_KEY        = random_password.secret_key.result
    POSTGRES_USER     = var.db_username
    POSTGRES_DB       = var.db_name
    POSTGRES_PASSWORD = random_password.db_password.result
  })
}
