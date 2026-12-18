# Inputs of the lab environment. Values that identify the AWS account live in
# terraform.tfvars (git-ignored); see terraform.tfvars.example.

variable "state_bucket_name" {
  description = "Name of the S3 bucket that keeps the Terraform state (globally unique, contains the account ID)"
  type        = string
}
