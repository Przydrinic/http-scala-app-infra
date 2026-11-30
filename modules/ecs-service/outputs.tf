output "cluster_name" {
  value = aws_ecs_cluster.this.name
}

output "cluster_arn" {
  value = aws_ecs_cluster.this.arn
}

output "service_name" {
  value = aws_ecs_service.this.name
}

output "service_arn" {
  value = aws_ecs_service.this.id
}

output "task_family" {
  value = aws_ecs_task_definition.this.family
}

output "app_container_name" {
  value = local.app_container
}

output "execution_role_arn" {
  value = aws_iam_role.execution.arn
}

output "task_role_arn" {
  value = aws_iam_role.task.arn
}

output "image_tag_parameter_name" {
  value = aws_ssm_parameter.image_tag.name
}

output "image_tag_parameter_arn" {
  value = aws_ssm_parameter.image_tag.arn
}

output "app_log_group" {
  value = aws_cloudwatch_log_group.app.name
}

output "metrics_namespace" {
  value = local.metrics_namespace
}

output "task_definition_container_definitions" {
  description = "Rendered container definitions JSON (useful for tests and debugging)."
  value       = aws_ecs_task_definition.this.container_definitions
}
