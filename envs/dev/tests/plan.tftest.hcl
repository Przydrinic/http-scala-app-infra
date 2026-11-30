# Offline plan tests: run with `terraform test` - no AWS credentials needed.

mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = {
      names = ["eu-central-1a", "eu-central-1b", "eu-central-1c"]
    }
  }

  mock_data "aws_region" {
    defaults = {
      region = "eu-central-1"
    }
  }

  mock_data "aws_iam_openid_connect_provider" {
    defaults = {
      arn = "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }

  mock_resource "aws_ssm_parameter" {
    defaults = {
      arn            = "arn:aws:ssm:eu-central-1:123456789012:parameter/http-scala-app-dev/image-tag"
      insecure_value = "bootstrap"
    }
  }

  mock_resource "aws_ecr_repository" {
    defaults = {
      arn            = "arn:aws:ecr:eu-central-1:123456789012:repository/http-scala-app-dev"
      repository_url = "123456789012.dkr.ecr.eu-central-1.amazonaws.com/http-scala-app-dev"
    }
  }

  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/mock"
    }
  }

  mock_resource "aws_cloudwatch_log_group" {
    defaults = {
      arn = "arn:aws:logs:eu-central-1:123456789012:log-group:mock"
    }
  }
  mock_resource "aws_lb" {
    defaults = {
      arn      = "arn:aws:elasticloadbalancing:eu-central-1:123456789012:loadbalancer/app/mock/0123456789abcdef"
      dns_name = "http-scala-app-dev-123.eu-central-1.elb.amazonaws.com"
    }
  }

  mock_resource "aws_lb_target_group" {
    defaults = {
      arn = "arn:aws:elasticloadbalancing:eu-central-1:123456789012:targetgroup/mock/0123456789abcdef"
    }
  }

  mock_resource "aws_lb_listener" {
    defaults = {
      arn = "arn:aws:elasticloadbalancing:eu-central-1:123456789012:listener/app/mock/0123456789abcdef/0123456789abcdef"
    }
  }

  mock_resource "aws_ecs_cluster" {
    defaults = {
      arn = "arn:aws:ecs:eu-central-1:123456789012:cluster/http-scala-app-dev"
    }
  }

  mock_resource "aws_ecs_service" {
    defaults = {
      id = "arn:aws:ecs:eu-central-1:123456789012:service/http-scala-app-dev/http-scala-app-dev"
    }
  }

  mock_resource "aws_ecs_task_definition" {
    defaults = {
      arn = "arn:aws:ecs:eu-central-1:123456789012:task-definition/http-scala-app-dev:1"
    }
  }

  mock_resource "aws_iam_openid_connect_provider" {
    defaults = {
      arn = "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com"
    }
  }
}

run "http_only_by_default" {
  command = apply

  assert {
    condition     = length(module.network.public_subnet_ids) == 2
    error_message = "Expected two public subnets across two AZs."
  }

  assert {
    condition     = startswith(output.app_url, "http://")
    error_message = "Without a certificate the app should be served over plain HTTP."
  }

  assert {
    condition     = output.github_app_repo_variables.ECS_CLUSTER == "http-scala-app-dev"
    error_message = "Unexpected cluster name."
  }
}

run "task_definition_wiring" {
  command = apply

  assert {
    condition = (
      jsondecode(module.service.task_definition_container_definitions)[0].image
      == "123456789012.dkr.ecr.eu-central-1.amazonaws.com/http-scala-app-dev:bootstrap"
    )
    error_message = "App image must be <ecr repo>:<tag from SSM>."
  }

  assert {
    condition = contains(
      [for e in jsondecode(module.service.task_definition_container_definitions)[0].environment : "${e.name}=${e.value}"],
      "API_HOST=https://api.country.is/"
    )
    error_message = "API_HOST must be passed to the app container."
  }

  assert {
    condition = strcontains(
      [for e in jsondecode(module.service.task_definition_container_definitions)[1].environment : e.value if e.name == "AOT_CONFIG_CONTENT"][0],
      "targets: [\"localhost:8080\"]"
    )
    error_message = "Collector must scrape the app's /metrics on localhost."
  }
}

run "https_when_certificate_given" {
  command = apply

  variables {
    certificate_arn = "arn:aws:acm:eu-central-1:123456789012:certificate/abc"
  }

  assert {
    condition     = startswith(output.app_url, "https://")
    error_message = "With a certificate the app URL should be HTTPS."
  }

  assert {
    condition     = module.alb.https_enabled
    error_message = "HTTPS listener should be enabled."
  }
}
