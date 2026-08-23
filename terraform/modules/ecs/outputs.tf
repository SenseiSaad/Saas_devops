output "cluster_id" {
  description = "ECS cluster ID"
  value       = aws_ecs_cluster.this.id
}

output "cluster_name" {
  description = "ECS cluster name"
  value       = aws_ecs_cluster.this.name
}

output "service_name" {
  description = "ECS service name"
  value       = aws_ecs_service.this.name
}

output "service_id" {
  description = "ECS service ID (ARN)"
  value       = aws_ecs_service.this.id
}

output "log_group_name" {
  description = "CloudWatch log group name"
  value       = aws_cloudwatch_log_group.this.name
}

output "task_definition_arn" {
  description = "Task definition ARN"
  value       = aws_ecs_task_definition.this.arn
}

output "autoscaling_min_capacity" {
  description = "Auto scaling min task count"
  value       = var.enable_autoscaling ? var.desired_count : null
}

output "autoscaling_max_capacity" {
  description = "Auto scaling max task count"
  value       = var.enable_autoscaling ? var.max_capacity : null
}

output "scaling_policy_names" {
  description = "Names of the auto scaling policies"
  value = var.enable_autoscaling ? compact([
    aws_appautoscaling_policy.cpu[0].name,
    var.alb_arn != "" ? aws_appautoscaling_policy.alb_requests[0].name : null,
  ]) : []
}
