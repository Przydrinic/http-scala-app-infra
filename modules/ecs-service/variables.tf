variable "name" {
  description = "Service name; also used for cluster, task family, log groups and IAM roles."
  type        = string
}

variable "environment" {
  description = "Environment name (dev, prod, ...)."
  type        = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  description = "Subnets to run tasks in."
  type        = list(string)
}

variable "alb_security_group_id" {
  type = string
}

variable "target_group_arn" {
  type = string
}

variable "lb_listener_arns" {
  description = "Listener ARNs, passed only to order creation (target group must be attached before the service)."
  type        = list(string)
}

variable "image_repository_url" {
  description = "ECR repository URL (without tag)."
  type        = string
}

variable "initial_image_tag" {
  description = "Image tag written to SSM on first creation. Afterwards the app pipeline owns the value."
  type        = string
  default     = "bootstrap"
}

variable "container_port" {
  type    = number
  default = 8080
}

variable "app_environment" {
  description = "Extra environment variables for the app container (merged over the defaults)."
  type        = map(string)
  default     = {}
}

variable "cpu" {
  description = "Task CPU units (1024 = 1 vCPU)."
  type        = number
  default     = 512
}

variable "memory" {
  description = "Task memory in MiB."
  type        = number
  default     = 1024
}

variable "cpu_architecture" {
  description = "X86_64 or ARM64. Must match the architecture of the pushed image."
  type        = string
  default     = "X86_64"
}

variable "desired_count" {
  description = "Initial number of tasks (autoscaling takes over afterwards)."
  type        = number
  default     = 1
}

variable "min_count" {
  type    = number
  default = 1
}

variable "max_count" {
  type    = number
  default = 3
}

variable "cpu_target_percent" {
  type    = number
  default = 60
}

variable "use_fargate_spot" {
  description = "Run on Fargate Spot (~70% cheaper, tasks may be interrupted)."
  type        = bool
  default     = false
}

variable "container_insights" {
  description = "Enable ECS Container Insights (extra CloudWatch cost)."
  type        = bool
  default     = false
}

variable "log_retention_days" {
  type    = number
  default = 14
}

variable "otel_collector_image" {
  description = "AWS Distro for OpenTelemetry collector image."
  type        = string
  default     = "public.ecr.aws/aws-observability/aws-otel-collector:v0.51.0"
}
