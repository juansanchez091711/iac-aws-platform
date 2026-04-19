locals {
  env            = "prod"
  region         = "us-east-1"
  aws_account_id = "987654321098"
  cost_center    = "Platform-prod"

  eks_node_instance_type = "m5.xlarge"
  eks_desired_nodes      = 3
  eks_min_nodes          = 3
  eks_max_nodes          = 10

  rds_instance_class     = "db.r6g.large"
  rds_multi_az           = true        

  vpc_cidr = "10.2.0.0/16"
}