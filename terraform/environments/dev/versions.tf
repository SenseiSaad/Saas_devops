terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }

  # Remote state with DynamoDB locking (industry standard, no local .tfstate).
  # Bucket name includes the account id to avoid collisions with other projects.
  # The bucket + table must be created first via terraform/bootstrap.
  backend "s3" {
    bucket         = "saas-task-platform-tfstate-729049749833"
    key            = "dev/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "saas-task-platform-tfstate-lock"
    encrypt        = true
  }
}
