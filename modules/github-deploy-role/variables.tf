variable "name" {
  description = "IAM role name."
  type        = string
}

variable "github_repository" {
  description = "owner/repo of the application repository allowed to assume the role."
  type        = string
}

variable "github_environment" {
  description = "GitHub Actions environment the deploy job must run in."
  type        = string
}

variable "ecr_repository_arn" {
  type = string
}

variable "ecs_service_arn" {
  type = string
}

variable "pass_role_arns" {
  description = "Task execution + task role ARNs that the new task definition references."
  type        = list(string)
}

variable "image_tag_parameter_arn" {
  type = string
}
