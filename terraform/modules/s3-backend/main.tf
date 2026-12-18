# State bucket: 1 bucket + 3 settings = 4 resources.
# Called by: envs/lab/main.tf (module "s3-backend")

# 1) The bucket
resource "aws_s3_bucket" "ded-s3" {
  bucket = var.s3_bucket_ded_s3
  tags   = var.common_tags
}

# 2) Versioning: older state versions are kept
resource "aws_s3_bucket_versioning" "ded-s3-version" {
  bucket = aws_s3_bucket.ded-s3.id

  versioning_configuration {
    status = "Enabled"
  }
}

# 3) Encryption at rest
resource "aws_s3_bucket_server_side_encryption_configuration" "ded-s3-encrypt" {
  bucket = aws_s3_bucket.ded-s3.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# 4) No public access at all (all four switches on)
resource "aws_s3_bucket_public_access_block" "ded-s3-pubaccess" {
  bucket = aws_s3_bucket.ded-s3.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
