# VPC built with the community module terraform-aws-modules/vpc.
# Called by: envs/lab/main.tf (module "vpc")

module "aws-vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name            = var.vpc_name
  cidr            = var.vpc_cidr
  azs             = var.vpc_zones
  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets

  enable_nat_gateway      = false # no NAT gateway: ~35 USD/month saved in a lab
  map_public_ip_on_launch = true  # nodes in public subnets get a public IP
  enable_dns_hostnames    = true  # required by EKS

  # Kubernetes picks load balancer subnets by these tags
  public_subnet_tags  = { "kubernetes.io/role/elb" = 1 }
  private_subnet_tags = { "kubernetes.io/role/internal-elb" = 1 }

  tags = var.common_tags
}
