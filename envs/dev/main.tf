locals {
  name = "${var.project}-${var.environment}"
}

module "network" {
  source = "../../modules/network"

  name       = local.name
  cidr_block = var.vpc_cidr
}

module "ecr" {
  source = "../../modules/ecr"

  name = local.name
}

module "alb" {
  source = "../../modules/alb"

  name              = local.name
  vpc_id            = module.network.vpc_id
  vpc_cidr_block    = var.vpc_cidr
  subnet_ids        = module.network.public_subnet_ids
  target_port       = 8080
  health_check_path = "/health"
  certificate_arn   = var.certificate_arn
}

module "service" {
  source = "../../modules/ecs-service"

  name        = local.name
  environment = var.environment

  vpc_id                = module.network.vpc_id
  subnet_ids            = module.network.public_subnet_ids
  alb_security_group_id = module.alb.security_group_id
  target_group_arn      = module.alb.target_group_arn
  lb_listener_arns      = module.alb.listener_arns

  image_repository_url = module.ecr.repository_url
  container_port       = 8080

  app_environment = {
    API_HOST = var.geolocation_api_host
  }

  cpu              = var.task_cpu
  memory           = var.task_memory
  min_count        = var.min_count
  max_count        = var.max_count
  use_fargate_spot = var.use_fargate_spot
}

module "app_deploy_role" {
  source = "../../modules/github-deploy-role"

  name                    = "${local.name}-gha-deploy"
  github_repository       = "${var.github_org}/${var.app_repo}"
  github_environment      = var.environment
  ecr_repository_arn      = module.ecr.repository_arn
  ecs_service_arn         = module.service.service_arn
  pass_role_arns          = [module.service.execution_role_arn, module.service.task_role_arn]
  image_tag_parameter_arn = module.service.image_tag_parameter_arn
}
