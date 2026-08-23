# Cost Notes

> Do not treat any number here as a quote. Verify against the AWS pricing page for
> your region and usage. Prices below are rough us-east-1 on-demand indications.

## Continuous (runs every hour you keep it up)
- **NAT Gateway:** ~$0.045/hr (~$32/mo) + data-processing per GB. This is the biggest
  steady cost and exists only so private tasks can reach the internet. Use VPC endpoints
  to remove it, or accept it for the short test window.
- **RDS db.t3.micro Single-AZ:** ~$0.017/hr (~$12-15/mo) + storage (~$0.115/GB-mo for 20GB).
- **ECS Fargate:** billed per vCPU-hour + per GB-hour while tasks run. 1 task at
  256 CPU / 512 MB is cheap (fraction of a cent/hr) if left running 24/7.
- **ALB:** ~$0.0225/hr (~$16/mo) + LCU charges.
- **CloudFront:** pay per request + data transfer out (low for a test).
- **S3:** storage + requests (tiny for a static site).
- **Secrets Manager:** ~$0.40/secret/mo.
- **DynamoDB (lock):** PAY_PER_REQUEST, near $0 at this scale.
- **State S3 bucket:** storage + requests, near $0.

Rough steady total if left up ~2 weeks: dominated by NAT + ALB + RDS, on the order of
**tens of dollars**, not hundreds. Still: destroy when done.

## Usage-based (mostly free at test scale)
- ECR storage, CloudFront requests, S3 requests, data transfer, alarm evaluations.

## What to destroy when testing is finished
- Tear down the dev environment (`terraform destroy` in environments/dev). This removes
  ECS, ALB, RDS, frontend, monitoring — but NOT the bootstrap state bucket/lock table.
- Optionally destroy bootstrap too (`terraform destroy` in bootstrap/) once no state remains.
- RDS has `skip_final_snapshot = true` so destroy is clean; if you want a snapshot, change
  that before destroy.

## Upgrades for real production
- Multi-AZ RDS, NAT per-AZ (or VPC endpoints), WAF on ALB/CloudFront, autoscaling,
  larger Fargate sizes, RDS rotation Lambda, log retention > 7 days, backup/DR strategy.

## Intentionally excluded for budget (can add later)
- NAT Gateway was excluded in the original plan; it is enabled now for the test window.
- Aurora, ElastiCache, EKS, WAF, OpenSearch, MSK — none needed for this workload.
