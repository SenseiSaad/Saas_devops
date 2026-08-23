# Architecture

## Problem being solved

We have a working local SaaS task app (Django + Next.js in Docker). To run it for
real, demonstrate operational behavior, and break it on purpose, it needs a
network, compute, a managed database, a way to ship images, a way to serve the
frontend, observability, and a safe place for secrets and state. The goal is a
reproducible, modular infrastructure that a mid-level DevOps engineer can explain
in an interview — not the largest possible AWS footprint.

## Topology

```
Internet
   |
   |  (HTTP :80 / HTTPS :443)
   v
Application Load Balancer  (public subnets)
   |  /health health check -> 200
   v
ECS Fargate service  (private app subnets, 1-2 tasks)
   |  Django + Gunicorn :8000
   |  reads secrets from Secrets Manager
   v
RDS PostgreSQL  (private db subnets, Single-AZ)
```

Frontend is served separately:

```
Browser
   |
   v
CloudFront (us-east-1 cert)  ->  S3 (private, OAC only)
```

Image supply chain:

```
docker build -> ECR (private) -> Fargate pulls on deploy
```

Control plane:

```
Terraform -> S3 (state) + DynamoDB (lock)
GitHub Actions -> OIDC -> IAM role -> deploy
```

## Why these boundaries

- **Public subnets hold only the ALB** (and the NAT GW). Nothing else is publicly reachable.
- **App subnets are private**; ECS tasks get no public IP and are reached only via the ALB SG.
- **DB subnets are private**; RDS is not publicly accessible and only accepts 5432 from the ECS SG.
- **NAT Gateway** exists so private tasks can pull images from ECR, read Secrets Manager, and
  install packages. It is a single NAT (not per-AZ) to keep cost down for a short-lived test.

## Module map

`networking` (VPC/subs/SGs/NAT) · `ecr` · `secrets` · `rds` · `iam` (exec/task + GitHub OIDC) ·
`alb` · `ecs` · `frontend` (S3+CloudFront) · `acm` (region + us-east-1) · `dns` (Route 53) ·
`monitoring` (CloudWatch alarms + SNS) · `bootstrap` (state bucket + lock table).

## What we deliberately did NOT do

- No EKS (Fargate is enough and simpler to reason about).
- No Aurora (cost; RDS PostgreSQL meets the need).
- No ElastiCache, no WAF by default (can be added; see DECISIONS).
- No NAT per-AZ (one NAT; documented trade-off).

## Measurements

All operational numbers are TBD until we actually run and measure:

- Baseline deployment time: TBD
- Automated deployment time: TBD
- Time-to-detect unhealthy target: TBD
- Time-to-replace crashed task: TBD
