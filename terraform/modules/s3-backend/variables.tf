variable "s3_bucket_ded_s3" {
  description = "Bucket name (globally unique)"
  type        = string
}

variable "common_tags" {
  description = "Tags for every resource (envs/lab/locals.tf)"
  type        = map(string)
  default     = {}
}
