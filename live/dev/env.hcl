locals {
  env            = "dev"
  region         = "us-east-1"
  aws_account_id = "123456789012"    
  cost_center    = "Platform-dev"

    
  eks_node_instance_type = "t3.micro"
  eks_desired_nodes      = 1
  eks_min_nodes          = 1
  eks_max_nodes          = 2

  rds_instance_class     = "db.t3.small"
  rds_multi_az           = false    

  vpc_cidr = "10.0.0.0/16"
}