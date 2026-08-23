# Decisions

Each decision records the problem, the alternatives considered, the trade-off, and
what changes at scale.

## VPC with 3 tiers across 2 AZs
- **Problem:** app, DB, and edge traffic need isolation and failure domains.
- **Selected:** 1 VPC, 2 public / 2 app / 2 db subnets.
- **Alternatives:** single AZ (no failure isolation), single tier (no isolation).
- **Trade-off:** more subnets to manage; cheap (subnets are free).
- **At scale:** add more app subnets per AZ; keep DB in its own tier.

## No public IPs on ECS / RDS
- **Problem:** direct internet exposure = attack surface.
- **Selected:** tasks and DB live in private subnets; only ALB is public.
- **Trade-off:** tasks need a route out for image pulls / secrets -> NAT required.
- **At scale:** same pattern; NAT per-AZ for AZ failure independence.

## NAT Gateway (single, enabled)
- **Problem:** private tasks must reach ECR, Secrets Manager, and package mirrors.
- **Alternatives:** (a) no NAT + VPC endpoints, (b) NAT per-AZ, (c) public IPs (rejected).
- **Selected:** single NAT GW.
- **Trade-off:** ~$0.045/hr (~$32/mo) continuous cost; single point of failure for egress.
- **Why it differs from the original budget plan:** the original brief excluded NAT for
  cost; the user later lifted the budget for a 1-2 week hardcore test where the app
  must actually run. NAT is the lowest-friction way to make private tasks functional.
- **At scale:** move to NAT per-AZ or VPC endpoints (S3/ECR/Secrets/Logs) to remove the
  single egress failure point and avoid NAT data-processing charges.

## ECS Fargate (not EC2, not EKS)
- **Problem:** run Docker containers without patching hosts or running a control plane.
- **Selected:** Fargate.
- **vs EC2:** no host OS maintenance, less control, potentially higher $ at high density.
- **vs EKS:** far less operational overhead; EKS worth it only with many teams/services.
- **At scale:** if you need node-level control or bin-packing density, EC2 ASG; if you
  run many Kubernetes workloads, EKS.

## ECS Service Auto Scaling (Application Auto Scaling)
- **Problem:** under load, one task gets overwhelmed; ALB can only balance what exists.
- **Selected:** `aws_appautoscaling_target` (min = desired_count, max configurable) with two
  TargetTrackingScaling policies — CPU average 70% and ALBRequestCountPerTarget (per task).
- **Alternatives:** step scaling (more tuning), scheduled scaling (predictable peaks),
  nothing (manual desired_count only).
- **Trade-off:** target tracking can scale in/out with cooldowns (300s in / 60s out); two
  policies take the higher desired count, so they self-reinforce rather than conflict.
- **Why ALBRequestCountPerTarget:** directly ties task count to request pressure, the
  user-visible metric, so the ALB has more healthy targets to divide traffic across.
- **Note:** Application Auto Scaling uses its AWS-managed service-linked role
  (`ecs.application-autoscaling.amazonaws.com`), auto-created on first use; we do not
  manage that role. `desired_count` stays as the autoscaling floor.

## ALB (not NLB)
- **Problem:** need HTTP routing, health checks on `/health`, and TLS termination.
- **Selected:** ALB.
- **vs NLB:** NLB is L4, no HTTP health checks / no path routing; ALB gives `/health` 200 check.
- **At scale:** ALB is fine; consider multiple target groups / listeners for more services.

## RDS PostgreSQL, Single-AZ first
- **Problem:** need a managed relational store without running Postgres on EC2.
- **Selected:** RDS, Single-AZ `db.t3.micro`, encrypted, 7-day backups.
- **vs self-managed:** no patching/backup automation; vs Aurora: much cheaper.
- **Trade-off:** no automatic DB failover; an instance failure = outage until recovered.
- **At scale:** set `multi_az = true` for standby failover; scale instance class / storage.

## Secrets Manager (not env vars, not SSM)
- **Problem:** SECRET_KEY and DB password must not live in code, tfvars, or task def.
- **Selected:** one combined secret; ECS injects keys as env vars at runtime.
- **vs SSM Parameter Store:** Secrets Manager has rotation + native ECS integration; fine here.
- **Trade-off:** per-secret cost (~$0.40/secret/mo).
- **At scale:** add rotation Lambda for the DB credential.

## S3 + CloudFront for the frontend (static export)
- **Problem:** Next.js app is fully client-side; no server runtime needed.
- **Selected:** `next export` -> S3 (OAC, no public access) -> CloudFront.
- **vs ECS for frontend:** cheaper, scales to zero compute, CDN caching; no container to run.
- **Trade-off:** must rebuild + sync on every frontend change; SPA fallback via 403/404 -> index.html.
- **At scale:** add WAF on CloudFront, more cache behaviors, multi-region bucket replication.

## Remote state in S3 + DynamoDB lock
- **Problem:** local `terraform.tfstate` collides and risks leaks/secrets.
- **Selected:** S3 backend with versioning + KMS + block public, DynamoDB for locking.
- **Trade-off:** bootstrap step required before first apply.
- **At scale:** same; consider state separation per environment/team.

## GitHub OIDC (not static keys)
- **Problem:** CI needs AWS access without long-lived keys.
- **Selected:** OIDC provider + deploy role scoped to specific resources.
- **Trade-off:** one-time provider setup.
- **At scale:** scope per-repo/branch with `sub` conditions.

## Region vs us-east-1 for ACM
- **Problem:** CloudFront requires its cert in us-east-1; ALB cert must be in the ALB region.
- **Selected:** the deployment region is us-east-1, so a **single** existing ACM cert
  (already owned) serves both the ALB and CloudFront. The `acm` module (which would
  provision two certs for a non-us-east-1 ALB region) is kept in the repo but not wired
  in, since certs/Route 53 already exist for `project.saadops.site`.
- **Trade-off:** two certs to manage when the ALB region differs from us-east-1; in that
  case enable the `acm` module (it uses an aliased `aws.us_east_1` provider).
- **Requirement:** the existing cert must list SANs `project.saadops.site`,
  `www.project.saadops.site`, and `api.project.saadops.site`.

