output "app_url" {
  value = "${var.certificate_arn == null ? "http" : "https"}://${module.alb.dns_name}"
}

# Values to configure as GitHub Actions variables in the app repo (environment "dev").
output "github_app_repo_variables" {
  value = {
    AWS_REGION          = var.aws_region
    AWS_DEPLOY_ROLE_ARN = module.app_deploy_role.role_arn
    ECR_REPOSITORY      = module.ecr.repository_name
    ECS_CLUSTER         = module.service.cluster_name
    ECS_SERVICE         = module.service.service_name
    ECS_TASK_FAMILY     = module.service.task_family
    ECS_CONTAINER_NAME  = module.service.app_container_name
    IMAGE_TAG_PARAMETER = module.service.image_tag_parameter_name
  }
}

output "app_log_group" {
  value = module.service.app_log_group
}

output "metrics_namespace" {
  value = module.service.metrics_namespace
}
