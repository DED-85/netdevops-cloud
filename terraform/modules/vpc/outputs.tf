output "vpc_id" {
  description = "VPC ID"
  value       = module.aws-vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.aws-vpc.public_subnets
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.aws-vpc.private_subnets
}
