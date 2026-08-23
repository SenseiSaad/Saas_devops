# Problems & Open Items

Known limitations and things to verify during the live test. This file is for
engineering honesty, not a feature list.

## Design limitations
- **Single NAT Gateway** is a single egress failure point. Acceptable for a short test,
  not for production. Fix: NAT per-AZ or VPC endpoints.
- **Single-AZ RDS** has no automatic failover. Planned; flip `multi_az = true` to change.
- **No autoscaling policy.** Scaling is manual via `desired_count`. Target-tracking on CPU
  can be added; not yet implemented to keep the first version simple and explainable.
- **`desired_count = 1` by default** means a task crash = brief outage. Set to 2 for HA tests.
- **No WAF.** Malicious traffic reaches the ALB directly. Add AWS WAF if threat-testing.
- **Secrets have `recovery_window_in_days = 0`** (force-delete) for fast teardown. Production
  should use 7+ for recovery. This is a deliberate trade-off for a throwaway environment.
- **`skip_final_snapshot = true`** on RDS for clean destroy. Production should snapshot.

## Things to verify live (do not claim success yet)
- Fargate can actually pull the ECR image (repo exists, image pushed, execution role correct).
- Django boots and `/health` returns 200 so the ALB marks targets healthy.
- Secrets Manager injection maps to the env vars the Django settings expect.
- CloudFront serves the static export and SPA routes fall back to index.html.
- Alarms actually fire under the intended conditions.

## Build-time issues already resolved (app, not infra)
- `npm install` failed on a pinned `typescript@5.3.0`; switched to caret ranges.
- `Dockerfile.frontend` had an invalid `COPY ... 2>/dev/null`; removed.
- Django `collectstatic` needed `STATIC_ROOT`; set in settings.

## Custom domain (project.saadops.site)
- ACM + Route 53 already exist; Terraform references them via `acm_certificate_arn` and
  `hosted_zone_id` variables (no cert provisioning). Because the region is us-east-1, a
  single cert serves both ALB and CloudFront.
- **Cert SAN requirement:** the existing cert must include `project.saadops.site`,
  `www.project.saadops.site`, and `api.project.saadops.site`. If `api` is missing, add it
  or the ALB HTTPS listener / api DNS alias will fail.
- DNS (Route 53 A records) only creates when `hosted_zone_id` is supplied; until then the
  app is reachable via the ALB DNS name and the CloudFront default domain.
- Frontend must be built with `NEXT_PUBLIC_API_URL=https://api.project.saadops.site` so the
  browser calls the API subdomain (Django CORS already allows the apex/www origins).

## Risks not yet tested
- ACM + Route 53 only execute when `domain_name` is set; untested without a real domain.
- OIDC provider thumbprint is the well-known GitHub value; confirm it still matches.
- ECS `containerInsights` adds a small CloudWatch cost; acceptable.
