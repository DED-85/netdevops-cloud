output "github_ci_role_arn" {
  description = "ARN of the CI role (put it in the GitHub workflow)"
  value       = aws_iam_role.ded-github-ci.arn
}
