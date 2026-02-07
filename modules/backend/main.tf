resource "aws_s3_bucket" "terraform_state" {
  bucket = "${var.app_name}-terraform-state"
  
  tags = {
    Name        = "Terraform State Bucket"
    Environment = var.environment
    Project     = var.app_name
  }
}

resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id
  
  versioning_configuration {
    status = "Enabled"
  }
}

# resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
#   bucket = aws_s3_bucket.terraform_state.id
  
#   rule {
#     apply_server_side_encryption_by_default {
#       sse_algorithm = "AES256" // 
#     }
#   }
# }

resource "aws_dynamodb_table" "terraform_state_lock" {
  name           = "${var.app_name}-terraform-lock"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "LockID" // Primary key
  
  attribute {
    name = "LockID" // Primary key attribute
    type = "S" // String type
  }
  
  tags = {
    Name    = "Terraform State Lock"
    Project = var.app_name
  }
}