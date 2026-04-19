include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../modules/networking"
}

locals {
  env_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  env      = local.env_vars.locals.env
}

inputs = {
  name             = "Platform-${local.env}"
  vpc_cidr         = local.env_vars.locals.vpc_cidr
  azs              = ["us-east-1a", "us-east-1b", "us-east-1c"]

  # Subnets
  private_subnets  = [
    cidrsubnet(local.env_vars.locals.vpc_cidr, 4, 1),
    cidrsubnet(local.env_vars.locals.vpc_cidr, 4, 2),
    cidrsubnet(local.env_vars.locals.vpc_cidr, 4, 3),
  ]
  public_subnets   = [
    cidrsubnet(local.env_vars.locals.vpc_cidr, 4, 11),
    cidrsubnet(local.env_vars.locals.vpc_cidr, 4, 12),
    cidrsubnet(local.env_vars.locals.vpc_cidr, 4, 13),
  ]
  intra_subnets    = [    # EKS Control Plane
    cidrsubnet(local.env_vars.locals.vpc_cidr, 4, 21),
    cidrsubnet(local.env_vars.locals.vpc_cidr, 4, 22),
    cidrsubnet(local.env_vars.locals.vpc_cidr, 4, 23),
  ]

  enable_nat_gateway     = true
  single_nat_gateway     = true   
  enable_dns_hostnames   = true
  enable_vpn_gateway     = false
}