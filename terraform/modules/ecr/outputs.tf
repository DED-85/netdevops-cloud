output "ecr_repo_url" {
  description = "Repository URL - used by docker push and Helm"
  value       = aws_ecr_repository.ded-ecr.repository_url
}

output "ecr_repo_arn" {
  description = "Repository ARN - used by the CI push policy (github-oidc)"
  value       = aws_ecr_repository.ded-ecr.arn
}
