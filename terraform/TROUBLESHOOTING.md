# Troubleshooting

## ECS tasks never become healthy (ALB 503)
1. `aws ecs describe-tasks` — check `stoppedReason` / `lastStatus`.
2. `aws logs tail /ecs/<project>-<env> --follow` — look for Django / Gunicorn errors,
   missing env, or DB connection failures.
3. Common causes:
   - Image not in ECR (push it: `scripts/build-and-push-backend.sh`).
   - Secret keys don't match env names the app reads (check `secret_keys` vs settings).
   - RDS not reachable: security group allows 5432 only from ECS SG; verify task is in
     app subnet with the ECS SG.
   - `POSTGRES_HOST` wrong: it is set from `module.rds.endpoint` — must match RDS endpoint.
   - Migrations not run: exec into a one-off task or run `manage.py migrate` via a task.

## Health check always failing
- `/health` must return HTTP 200 with no auth. Confirm the view is `AllowAny`.
- Target group `matcher = "200"` and `path = /health`. Check protocol is HTTP on 8000.
- `health_check_grace_period_seconds` gives the task time to boot.

## Tasks cannot pull image / read secret
- Execution role needs `ecr:GetAuthorizationToken` + `ecr:BatchGetImage` on the repo and
  `secretsmanager:GetSecretValue` on the secret ARN. Verify the policy ARNs.
- With no NAT, ECR/Secrets are unreachable -> enable NAT or add VPC endpoints.

## RDS connection refused
- `publicly_accessible = false` by design. App must connect from the private app subnet.
- SG: only the ECS SG may reach 5432. Confirm the ECS service uses `ecs_security_group_id`.
- Credentials come from Secrets Manager; ensure `POSTGRES_USER`/`POSTGRES_DB`/`POSTGRES_PASSWORD`
  keys exist in the secret.

## Terraform state lock error
- `terraform force-unlock <lock-id>` after confirming no apply is running.
- Ensure the bootstrap bucket + DynamoDB table exist before `terraform init` in dev.

## CloudFront serves old frontend
- Run `deploy-frontend.sh` (it syncs S3 and invalidates `/*`).
- Or `aws cloudfront create-invalidation --distribution-id <id> --paths "/*"`.

## ACM certificate stuck pending
- DNS validation records must be created in the hosted zone. Confirm `domain_name` and
  `hosted_zone_id` are set; check Route 53 for the `_<domain>` validation records.
- CloudFront cert must be in us-east-1 — handled by the `aws.us_east_1` provider.

## Plan shows "0 to add" unexpectedly
- Likely the `domain_name` variable is empty, so ACM/DNS modules are intentionally skipped.
