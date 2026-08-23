#!/usr/bin/env bash
# Build the Django backend image and push it to ECR.
# Usage: ./scripts/build-and-push-backend.sh <aws-region> <ecr-repo-url> <tag>
set -euo pipefail

REGION="${1:?aws-region required}"
REPO_URL="${2:?ecr repository url required}"
TAG="${3:-latest}"

aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "$(echo "$REPO_URL" | cut -d/ -f1)"

docker build -t "$REPO_URL:$TAG" -f docker/Dockerfile.backend backend
docker push "$REPO_URL:$TAG"

echo "Pushed $REPO_URL:$TAG"
