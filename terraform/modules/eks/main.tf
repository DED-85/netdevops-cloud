# EKS cluster built with the community module terraform-aws-modules/eks.
# Called by: envs/lab/main.tf (module "eks")

module "aws-eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name               = var.eks_name
  kubernetes_version = var.eks_version
  vpc_id             = var.vpc_id
  subnet_ids         = var.node_subnet_ids

  # The API is reachable from the admin laptop (kubectl)
  endpoint_public_access = true

  # The identity that creates the cluster becomes cluster admin
  enable_cluster_creator_admin_permissions = true

  # Cluster add-ons: DNS, kube-proxy, VPC networking for pods, pod identity
  addons = {
    coredns                = {}
    kube-proxy             = {}
    vpc-cni                = { before_compute = true }
    eks-pod-identity-agent = { before_compute = true }
  }

  # Worker nodes
  eks_managed_node_groups = {
    main = {
      instance_types = [var.node_type]
      desired_size   = var.node_count
      min_size       = 1
      max_size       = 3
    }
  }

  tags = var.common_tags
}
