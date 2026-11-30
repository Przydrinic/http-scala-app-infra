variable "name" {
  description = "ECR repository name."
  type        = string
}

variable "keep_images" {
  description = "How many images to retain."
  type        = number
  default     = 20
}

variable "force_delete" {
  description = "Allow `terraform destroy` to delete the repository even if it contains images."
  type        = bool
  default     = true
}
