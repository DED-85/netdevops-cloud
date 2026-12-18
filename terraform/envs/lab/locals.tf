# Shared tags: written once here, passed to every module (local.common_tags in main.tf).

locals {
  common_tags = {
    Project     = "netdevops"
    Owner       = "Allahverdi"
    Environment = "lab"
    ManagedBy   = "terraform"
  }
}
