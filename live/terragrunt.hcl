

locals {
    env_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
    env      = local.env_vars.locals.env
    region   = local.env_vars.locals.region
    account  = local.env_vars.locals.aws_account_id


common_tags = {
    Environment = local.env
    ManagedBy   = "Terraform"
    Project     = "Iac-aws-platform"
    Owner       = "Platform-team"
    CostCenter  = local.env_vars.locals.cost_center
  }
}


remote_state {
  backend = "s3"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    bucket         = "tfstate-${local.account}-${local.region}-${local.env}"
    key            = "${path_relative_to_include()}/terraform.tfstate"
    region         = local.region
    encrypt        = true
    dynamodb_table = "terraform-locks"

    # Versioning
    skip_bucket_versioning = false
  }
}


generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "aws" {
  region = "${local.region}"

  default_tags {
    tags = ${jsonencode(local.common_tags)}
  }

  assume_role {
    role_arn = "arn:aws:iam::${local.account}:role/TerraformExecutionRole"
  }
}
EOF
}

generate "versions" {
  path      = "versions_override.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
terraform {
  required_version = ">= 1.7.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.40"
    }
  }
}
EOF
}

inputs = merge(
  local.env_vars.locals,
  {
    tags = local.common_tags
  }
)