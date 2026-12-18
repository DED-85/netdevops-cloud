output "s3_bucket_ded_s3_name" {
  description = "Bucket name"
  value       = aws_s3_bucket.ded-s3.id
}

output "s3_bucket_ded_s3_arn" {
  description = "Bucket ARN"
  value       = aws_s3_bucket.ded-s3.arn
}
