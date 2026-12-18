# Lab environment: Terraform starts here.
# Which provider, which region, which modules and with which inputs.

# 1) Provider: AWS (downloaded by terraform init)
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# 2) Region: Frankfurt
provider "aws" {
  region = "eu-central-1"
}

# 3) State bucket (S3) - keeps the Terraform state, versioned and encrypted
module "s3-backend" {
  source           = "../../modules/s3-backend"
  s3_bucket_ded_s3 = var.state_bucket_name # <- terraform.tfvars (git-ignored)
  common_tags      = local.common_tags
}

# 4) Network: VPC across two availability zones, no NAT gateway (cost)
module "vpc" {
  source          = "../../modules/vpc"
  vpc_name        = "netdevops-lab-vpc"
  vpc_cidr        = "10.20.0.0/16"
  vpc_zones       = ["eu-central-1a", "eu-central-1b"]
  public_subnets  = ["10.20.1.0/24", "10.20.2.0/24"]
  private_subnets = ["10.20.10.0/24", "10.20.11.0/24"]
  common_tags     = local.common_tags
}

# 5) Image registry (ECR) - CI pushes the application image here
module "ecr" {
  source        = "../../modules/ecr"
  ecr_repo_name = "netdevops-demo"
  common_tags   = local.common_tags
}

# 6) Kubernetes cluster (EKS) - created for a demo, destroyed afterwards
#    terraform destroy -target=module.eks   (uninstall the Helm release first)
module "eks" {
  source          = "../../modules/eks"
  eks_name        = "netdevops-lab-eks"
  vpc_id          = module.vpc.vpc_id            # <- output of the VPC module
  node_subnet_ids = module.vpc.public_subnet_ids # <- output of the VPC module
  node_type       = "m7i-flex.large"             # allowed on the AWS Free plan
  node_count      = 2
  common_tags     = local.common_tags
}

# 7) GitHub Actions -> AWS without stored keys (OIDC). Only the main branch of the
#    app repo may assume the role, and it can only push to the ECR repository above.
#    GitHub puts immutable owner/repo IDs into the token subject: owner@id/repo@id.
module "github-oidc" {
  source       = "../../modules/github-oidc"
  github_repo  = "DED-85@192882624/netdevops-demo-app@1497598792"
  ecr_repo_arn = module.ecr.ecr_repo_arn
  common_tags  = local.common_tags
}
