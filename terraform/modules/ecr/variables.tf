variable "ecr_repo_name" {
  description = "Repository name, the last part of the image URL: .../netdevops-demo"
  type        = string
}

variable "common_tags" {
  description = "Tags for every resource (envs/lab/locals.tf)"
  type        = map(string)
  default     = {}
}
