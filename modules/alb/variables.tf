variable "name" {
  description = "Name for the ALB, target group and security group (max 32 chars)."
  type        = string
}

variable "vpc_id" {
  type = string
}

variable "vpc_cidr_block" {
  description = "VPC CIDR, used to restrict ALB egress to in-VPC targets."
  type        = string
}

variable "subnet_ids" {
  description = "Public subnets for the ALB (at least two AZs)."
  type        = list(string)
}

variable "target_port" {
  description = "Container port the ALB forwards to."
  type        = number
  default     = 8080
}

variable "health_check_path" {
  type    = string
  default = "/health"
}

variable "certificate_arn" {
  description = "Optional ACM certificate ARN. When set, an HTTPS listener is created and HTTP redirects to it."
  type        = string
  default     = null
}

variable "blocked_paths" {
  description = "Path patterns that the ALB answers with 404 instead of forwarding (max 5)."
  type        = list(string)
  default     = ["/metrics", "/metrics/*"]
}
