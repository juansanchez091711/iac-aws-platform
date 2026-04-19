# modules/networking/outputs.tf

output "vpc_id" {
  description = "ID de la VPC creada"
  value       = module.vpc.vpc_id
}

output "vpc_cidr_block" {
  description = "CIDR block de la VPC"
  value       = module.vpc.vpc_cidr_block
}

output "private_subnet_ids" {
  description = "IDs de las subnets privadas"
  value       = module.vpc.private_subnets
}

output "public_subnet_ids" {
  description = "IDs de las subnets públicas"
  value       = module.vpc.public_subnets
}

output "intra_subnet_ids" {
  description = "IDs de las subnets intra (sin internet, para EKS)"
  value       = module.vpc.intra_subnets
}

output "nat_gateway_ids" {
  description = "IDs de los NAT Gateways"
  value       = module.vpc.natgw_ids
}

output "vpc_endpoint_s3_id" {
  description = "ID del VPC endpoint para S3"
  value       = aws_vpc_endpoint.s3.id
}
