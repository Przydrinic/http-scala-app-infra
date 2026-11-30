# Partial configuration: the bucket name contains the AWS account ID, so it is
# supplied at init time:
#   terraform init -backend-config="bucket=<bootstrap output state_bucket>"
terraform {
  backend "s3" {
    key          = "envs/dev/terraform.tfstate"
    region       = "eu-central-1"
    encrypt      = true
    use_lockfile = true
  }
}
