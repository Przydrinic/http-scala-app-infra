output "dns_name" {
  value = aws_lb.this.dns_name
}

output "zone_id" {
  value = aws_lb.this.zone_id
}

output "security_group_id" {
  value = aws_security_group.alb.id
}

output "target_group_arn" {
  value = aws_lb_target_group.app.arn
}

output "arn_suffix" {
  value = aws_lb.this.arn_suffix
}

output "target_group_arn_suffix" {
  value = aws_lb_target_group.app.arn_suffix
}

output "listener_arns" {
  description = "Listener ARNs; the ECS service must depend on these so the target group is attached to the ALB first."
  value       = concat([aws_lb_listener.http.arn], aws_lb_listener.https[*].arn)
}

output "https_enabled" {
  value = local.https_enabled
}
