#!/usr/bin/env bash
# Build the Next.js frontend (static export) and deploy to S3 + invalidate CloudFront.
# Usage: ./scripts/deploy-frontend.sh <api-url> <bucket-name> <cloudfront-id> [region]
set -euo pipefail

API_URL="${1:?api url required (e.g. http://alb-dns or https://api.example.com)}"
BUCKET="${2:?s3 bucket name required}"
CF_ID="${3:?cloudfront distribution id required}"
REGION="${4:-us-east-1}"

export NEXT_PUBLIC_API_URL="$API_URL"

cd frontend
npm install
npm run build
cd ..

aws s3 sync frontend/out "s3://$BUCKET" --delete
aws cloudfront create-invalidation --distribution-id "$CF_ID" --paths "/*" --region "$REGION"

echo "Frontend deployed to s3://$BUCKET and invalidated $CF_ID"
