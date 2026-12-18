variable "eks_name" {
  description = "Cluster name (shown in the AWS console and in kubectl)"
  type        = string
}

variable "vpc_id" {
  description = "VPC of the cluster (output of modules/vpc)"
  type        = string
}

variable "node_subnet_ids" {
  description = "Subnets for the worker nodes (output of modules/vpc)"
  type        = list(string)
}

variable "node_type" {
  description = "Worker node instance type. Free plan accounts only allow some types (t3.medium is not one of them)"
  type        = string
  default     = "m7i-flex.large"
}

variable "node_count" {
  description = "Number of worker nodes"
  type        = number
  default     = 2
}

variable "common_tags" {
  description = "Tags for every resource (envs/lab/locals.tf)"
  type        = map(string)
  default     = {}
}

variable "eks_version" {
  description = "Kubernetes version"
  type        = string
  default     = "1.35"
}
