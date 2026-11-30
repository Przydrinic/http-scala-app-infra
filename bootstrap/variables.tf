variable "aws_region" {
  description = "AWS region for the state bucket and all IAM wiring."
  type        = string
  default     = "eu-central-1"
}

variable "project" {
  description = "Project name, used as a prefix for resource names."
  type        = string
  default     = "http-scala-app"
}

variable "github_org" {
  description = "GitHub organisation / user that owns the repositories."
  type        = string
  default     = "Przydrinic"
}

variable "infra_repo" {
  description = "Name of the infrastructure repository (this repo)."
  type        = string
  default     = "http-scala-app-infra"
}
