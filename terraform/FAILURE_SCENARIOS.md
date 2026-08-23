# Failure Scenarios

How the system is expected to behave under failure. Numbers marked TBD must be
measured during the live test — do not assume them.

## 1. ECS task crashes / becomes unhealthy
- ALB target group health check hits `/health`; an unhealthy task is deregistered.
- ECS service's desired count stays at N; the scheduler launches a replacement task
  in a healthy app subnet. Traffic keeps flowing through remaining healthy tasks.
- With `desired_count = 1`, a crash means a brief outage until replacement is healthy.
  With `desired_count = 2` (spread over 2 AZs), one crash causes no user-visible outage.
- `deployment_minimum_healthy_percent = 100` prevents scaling-in below N during deploys.

## 2. Bad deployment
- New task definition is rolled out; ALB only routes to tasks that pass `/health`.
- A broken image (e.g., Django fails to boot) -> target stays unhealthy -> ALB never
  sends it traffic -> old healthy tasks keep serving. Manual rollback: re-run
  `aws ecs update-service --force-new-deployment` with the last good task definition, or
  `terraform apply` the previous task definition revision.
- **Test idea:** deploy an image that exits immediately; confirm ALB keeps serving old tasks.

## 3. Traffic spike
- ECS is registered with Application Auto Scaling: `min = desired_count`, `max = max_capacity`
  (default 1 -> 4). Target-tracking policies scale out on average CPU > 70% or ALB requests
  per target > 100/min, scale in after a 300s cooldown.
- The ALB already balances across registered targets, so as tasks scale out, traffic is
  divided across more healthy tasks instead of saturating one.
- Manual override still works: `aws ecs update-service --desired-count N` (takes precedence
  until the next scaling action).
- **Test idea:** drive sustained load, watch CPU/memory alarms + task count climb, then stop
  load and confirm it scales back in after the cooldown. Record scale-out/in time (TBD).

## 4. RDS becomes unavailable
- **Single-AZ (current default):** instance failure or maintenance -> DB outage until the
  instance is recovered. This is NOT high availability. App returns 5xx while DB is down.
- **Multi-AZ (`multi_az = true`):** a standby in a second AZ automatically fails over;
  RDS updates the endpoint DNS. Recovery is automatic but still brief.
- **Test idea:** reboot the RDS instance with `--force-failover` (if Multi-AZ) or simply
  stop/start it (Single-AZ) and observe API errors and recovery time. Record TBD.

## 5. ALB target unhealthy
- ALB stops routing to the unhealthy target; `UnHealthyHostCount` alarm fires.
- If ALL targets unhealthy, ALB returns 503 to clients.

## 6. NAT Gateway failure
- Single NAT is a single egress point. If it fails, private tasks lose outbound internet
  (ECR pulls, Secrets reads, outbound calls) but inbound from ALB still works for already
  running tasks until they need egress. Fix: NAT per-AZ or VPC endpoints.

## 7. Secrets Manager unavailable
- ECS execution role cannot fetch the secret at task start -> task fails to start, target
  unhealthy, ALB 503. Existing running tasks keep their already-injected env (secrets are
  injected at start, not re-read per request).

## 8. State lock stuck
- A crashed `terraform apply` can leave a DynamoDB lock. Unlock with
  `terraform force-unlock <lock-id>` after confirming no apply is running.
