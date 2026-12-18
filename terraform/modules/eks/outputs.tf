output "eks_name" {
  description = "Cluster name - needed for aws eks update-kubeconfig"
  value       = module.aws-eks.cluster_name
}

output "eks_endpoint" {
  description = "Cluster API endpoint"
  value       = module.aws-eks.cluster_endpoint
}
