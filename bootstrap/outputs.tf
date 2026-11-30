output "state_bucket" {
  description = "Put this into envs/*/backend.tf (bucket = ...)."
  value       = aws_s3_bucket.tfstate.bucket
}

output "github_oidc_provider_arn" {
  value = aws_iam_openid_connect_provider.github.arn
}

output "infra_plan_role_arn" {
  description = "GitHub variable AWS_PLAN_ROLE_ARN in the infra repo."
  value       = aws_iam_role.infra_plan.arn
}

output "infra_apply_role_arn" {
  description = "GitHub variable AWS_APPLY_ROLE_ARN in the infra repo."
  value       = aws_iam_role.infra_apply.arn
}
