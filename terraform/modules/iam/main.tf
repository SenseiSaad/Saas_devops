data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  account_id    = data.aws_caller_identity.current.account_id
  region        = data.aws_region.current.name
  log_group_arn = "arn:aws:logs:${local.region}:${local.account_id}:log-group:/ecs/${var.project_name}-${var.environment}:*"
}

# ---------------------------------------------------------------------------
# ECS execution role: pulls images, writes logs, reads secrets
# ---------------------------------------------------------------------------
data "aws_iam_policy_document" "execution_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "execution" {
  name               = "${var.project_name}-${var.environment}-ecs-exec"
  assume_role_policy = data.aws_iam_policy_document.execution_assume.json

  tags = {
    Name = "${var.project_name}-${var.environment}-ecs-exec"
  }
}

data "aws_iam_policy_document" "execution" {
  statement {
    sid = "EcrPull"
    actions = [
      "ecr:GetAuthorizationToken",
      "ecr:BatchCheckLayerAvailability",
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage",
    ]
    resources = [var.ecr_repository_arn == "" ? "*" : var.ecr_repository_arn]
  }

  statement {
    sid = "CloudWatchLogs"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:CreateLogGroup",
    ]
    resources = [local.log_group_arn]
  }

  statement {
    sid       = "ReadSecret"
    actions   = ["secretsmanager:GetSecretValue"]
    resources = [var.secret_arn]
  }
}

resource "aws_iam_role_policy" "execution" {
  name   = "${var.project_name}-${var.environment}-ecs-exec-policy"
  role   = aws_iam_role.execution.id
  policy = data.aws_iam_policy_document.execution.json
}

# ---------------------------------------------------------------------------
# ECS task (application) role: least privilege. The Django app does not call
# AWS APIs at runtime, so this role carries no permissions beyond the trust.
# ---------------------------------------------------------------------------
resource "aws_iam_role" "task" {
  name               = "${var.project_name}-${var.environment}-ecs-task"
  assume_role_policy = data.aws_iam_policy_document.execution_assume.json

  tags = {
    Name = "${var.project_name}-${var.environment}-ecs-task"
  }
}

# ---------------------------------------------------------------------------
# GitHub OIDC provider + deploy role for CI/CD (no static AWS keys)
# ---------------------------------------------------------------------------
resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"] # GitHub OIDC thumbprint (stable)

  tags = {
    Name = "${var.project_name}-github-oidc"
  }
}

data "aws_iam_policy_document" "github_assume" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }
    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.github_repo}:*"]
    }
  }
}

resource "aws_iam_role" "github_actions" {
  name               = "${var.project_name}-${var.environment}-github-actions"
  assume_role_policy = data.aws_iam_policy_document.github_assume.json

  tags = {
    Name = "${var.project_name}-${var.environment}-github-actions"
  }
}

# Build the deploy policy from whatever ARNs are supplied (least privilege).
data "aws_iam_policy_document" "github_deploy" {
  # ECR
  dynamic "statement" {
    for_each = var.ecr_repository_arn == "" ? [] : [1]
    content {
      sid = "Ecr"
      actions = [
        "ecr:GetAuthorizationToken",
        "ecr:InitiateLayerUpload",
        "ecr:UploadLayerPart",
        "ecr:CompleteLayerUpload",
        "ecr:PutImage",
        "ecr:BatchCheckLayerAvailability",
        "ecr:GetDownloadUrlForLayer",
        "ecr:BatchGetImage",
      ]
      resources = [var.ecr_repository_arn]
    }
  }

  # Frontend bucket (build output upload)
  dynamic "statement" {
    for_each = var.frontend_bucket_arn == "" ? [] : [1]
    content {
      sid = "FrontendBucket"
      actions = [
        "s3:PutObject",
        "s3:DeleteObject",
        "s3:GetObject",
        "s3:ListBucket",
      ]
      resources = [
        var.frontend_bucket_arn,
        "${var.frontend_bucket_arn}/*",
      ]
    }
  }

  # CloudFront cache invalidation
  dynamic "statement" {
    for_each = var.cloudfront_arn == "" ? [] : [1]
    content {
      sid = "CloudFront"
      actions = [
        "cloudfront:CreateInvalidation",
      ]
      resources = [var.cloudfront_arn]
    }
  }

  # ECS deploy (force new deployment)
  dynamic "statement" {
    for_each = var.ecs_service_name == "" ? [] : [1]
    content {
      sid = "EcsDeploy"
      actions = [
        "ecs:UpdateService",
        "ecs:DescribeServices",
        "ecs:RegisterTaskDefinition",
        "iam:PassRole",
      ]
      resources = [
        "arn:aws:ecs:${local.region}:${local.account_id}:service/${var.ecs_cluster_name}/${var.ecs_service_name}",
        "arn:aws:ecs:${local.region}:${local.account_id}:cluster/${var.ecs_cluster_name}",
        aws_iam_role.execution.arn,
        aws_iam_role.task.arn,
      ]
    }
  }
}

resource "aws_iam_role_policy" "github_actions" {
  name   = "${var.project_name}-${var.environment}-github-actions-policy"
  role   = aws_iam_role.github_actions.id
  policy = data.aws_iam_policy_document.github_deploy.json
}
