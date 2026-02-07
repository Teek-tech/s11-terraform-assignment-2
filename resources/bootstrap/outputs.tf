output "s3_bucket_name" {
  description = "Name of the Terraform state S3 bucket"
  value       = module.backend.s3_bucket_name
}

output "dynamodb_table_name" {
  description = "Name of the Terraform state lock DynamoDB table"
  value       = module.backend.dynamodb_table_name
}