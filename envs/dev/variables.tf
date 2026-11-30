variable "aws_region" {
  type    = string
  default = "eu-north-1"
}

variable "project" {
  type    = string
  default = "http-scala-app"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "github_org" {
  type    = string
  default = "Przydrinic"
}

variable "app_repo" {
  description = "Application repository whose CD pipeline deploys to this environment."
  type        = string
  default     = "http-scala-app"
}

variable "infra_repo" {
  type    = string
  default = "http-scala-app-infra"
}

variable "vpc_cidr" {
  type    = string
  default = "10.20.0.0/16"
}

variable "certificate_arn" {
  description = "Optional ACM certificate for HTTPS on the ALB."
  type        = string
  default     = null
}

variable "geolocation_api_host" {
  description = "Upstream geolocation API base URL (API_HOST in the app)."
  type        = string
  default     = "https://api.country.is/"
}

variable "task_cpu" {
  type    = number
  default = 512
}

variable "task_memory" {
  type    = number
  default = 1024
}

variable "min_count" {
  type    = number
  default = 1
}

variable "max_count" {
  type    = number
  default = 2
}

variable "use_fargate_spot" {
  type    = bool
  default = true
}

variable "aws_account_id" {
  description = "The only AWS account Terraform is allowed to operate on (guards against applying with the wrong credentials)."
  type        = string
  default     = "023439859546"
}
