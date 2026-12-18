variable "github_repo" {
  description = "Repository allowed to use the CI role, in the token subject format: owner@id/repo@id (or owner/repo for older repos)"
  type        = string
}

variable "ecr_repo_arn" {
  description = "ARN of the ECR repository the CI role may push to"
  type        = string
}

variable "common_tags" {
  description = "Tags for every resource"
  type        = map(string)
}
