output "bucket_name" {
  description = "Name of the shared project S3 bucket."
  value       = aws_s3_bucket.project.bucket
}

output "bucket_arn" {
  description = "ARN of the shared project S3 bucket."
  value       = aws_s3_bucket.project.arn
}

output "bucket_region" {
  description = "AWS region of the shared project S3 bucket."
  value       = var.aws_region
}
