output "workspace" {
  description = "Active Terraform workspace."
  value       = terraform.workspace
}

output "bucket_name" {
  description = "Name of the S3 bucket for the active workspace."
  value       = aws_s3_bucket.main.id
}

output "bucket_arn" {
  description = "ARN of the S3 bucket for the active workspace."
  value       = aws_s3_bucket.main.arn
}

output "bucket_regional_domain_name" {
  description = "Regional domain name of the S3 bucket for the active workspace."
  value       = aws_s3_bucket.main.bucket_regional_domain_name
}

output "ai_bucket_name" {
  description = "Name of the AI S3 bucket for the active workspace."
  value       = module.ai_bucket.s3_bucket_id
}

output "ai_bucket_arn" {
  description = "ARN of the AI S3 bucket for the active workspace."
  value       = module.ai_bucket.s3_bucket_arn
}

output "ai_bucket_regional_domain_name" {
  description = "Regional domain name of the AI S3 bucket for the active workspace."
  value       = module.ai_bucket.s3_bucket_bucket_regional_domain_name
}
