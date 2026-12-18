# Remote state in S3 with a native lock file (no DynamoDB table needed).
# The bucket name holds the AWS account ID, so it is NOT stored in Git:
#   cp backend.hcl.example backend.hcl   # fill in the bucket name (backend.hcl is git-ignored)
#   terraform init -backend-config=backend.hcl
terraform {
  backend "s3" {
    key          = "lab/terraform.tfstate"
    region       = "eu-central-1"
    encrypt      = true
    use_lockfile = true
  }
}
