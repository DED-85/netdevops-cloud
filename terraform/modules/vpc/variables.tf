variable "vpc_name" {
  description = "VPC name (shown in the AWS console)"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR block, e.g. 10.20.0.0/16"
  type        = string
}

variable "vpc_zones" {
  description = "Availability zones, e.g. eu-central-1a, eu-central-1b"
  type        = list(string)
}

variable "public_subnets" {
  description = "Public subnets, one per zone (same order)"
  type        = list(string)
}

variable "private_subnets" {
  description = "Private subnets, one per zone (same order)"
  type        = list(string)
}

variable "common_tags" {
  description = "Tags for every resource (envs/lab/locals.tf)"
  type        = map(string)
  default     = {}
}
