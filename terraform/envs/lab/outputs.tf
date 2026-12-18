# Outputs of the lab environment (terraform output).

output "s3_bucket_ded_s3_name" {
  value = module.s3-backend.s3_bucket_ded_s3_name
}

output "s3_bucket_ded_s3_arn" {
  value = module.s3-backend.s3_bucket_ded_s3_arn
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.vpc.private_subnet_ids
}

output "ecr_repo_url" {
  description = "Image repository URL - used by helm install (image.repository)"
  value       = module.ecr.ecr_repo_url
}

output "ecr_repo_arn" {
  value = module.ecr.ecr_repo_arn
}

output "eks_name" {
  description = "Cluster name - used by aws eks update-kubeconfig"
  value       = module.eks.eks_name
}

output "eks_endpoint" {
  value = module.eks.eks_endpoint
}

output "github_ci_role_arn" {
  description = "Role for GitHub Actions (OIDC) - stored as the repo variable AWS_ROLE_ARN"
  value       = module.github-oidc.github_ci_role_arn
}
