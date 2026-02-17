# S3 Terraform Module

This module creates an S3 bucket with a "secure-by-default" approach. It simplifies the configuration of common S3 features such as versioning, encryption, logging, and lifecycle management.

## Features

*   **Security Enforced**:
    *   Blocks Public Access by default (BPA).
    *   Enforces Server-Side Encryption (AES256 or KMS).
    *   Enforces SSL/TLS transport.
*   **Data Management**:
    *   Versioning support (MFA Delete optional).
    *   Lifecycle rules for expiration and transitions (Glacier, etc.).
    *   Object Lock (WORM compliant) support.
    *   Replication configurations.
*   **Networking & Access**:
    *   CORS configuration.
    *   Bucket Policies (JSON).
    *   Access Control Lists (ACLs).
*   **Observability**:
    *   Access Logging to a target bucket.
    *   Inventory reports.
    *   Request metrics.

## Usage

### Simple Secure Bucket

```hcl
module "s3_bucket" {
  source = "../modules/s3"

  bucket_name = "my-company-data-bucket"
  environment = "prod"

  enable_versioning = true
  enable_encryption = true
}
```

### Advanced Usage with Lifecycle and Logging

```hcl
module "s3_archive" {
  source = "../modules/s3"

  bucket_name = "my-company-archive"
  environment = "prod"
  
  # Access Logging
  enable_access_logging = true
  logging_target_bucket = "my-logs-bucket"
  logging_prefix        = "s3-logs/"

  # Lifecycle Rule: Archive to Glacier after 90 days, expire after 365
  lifecycle_rules = [
    {
      id      = "archive-policy"
      enabled = true
      prefix  = "documents/"
      
      transitions = [
        {
          days          = 90
          storage_class = "GLACIER"
        }
      ]
      
      expiration_days = 365
    }
  ]

  tags = {
    Owner = "compliance"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `bucket_name` | Name of the S3 bucket (globally unique) | `string` | n/a | yes |
| `environment` | Environment name | `string` | n/a | yes |
| `project` | Project name for tagging | `string` | `""` | no |
| `acl` | Canned ACL for the bucket (private, public-read, etc.) | `string` | `"private"` | no |
| `enable_versioning` | Enable object versioning | `bool` | `false` | no |
| `enable_encryption` | Enable server-side encryption | `bool` | `true` | no |
| `encryption_type` | Encryption type (AES256 or KMS) | `string` | `"AES256"` | no |
| `kms_key_id` | KMS key ID (if using KMS) | `string` | `""` | no |
| `block_public_access` | Block all public access to the bucket | `bool` | `true` | no |
| `force_ssl` | Force SSL/TLS for all bucket operations | `bool` | `true` | no |
| `bucket_policy` | Bucket policy as JSON string | `string` | `""` | no |
| `lifecycle_rules` | List of lifecycle rules | `list(object)` | `[]` | no |
| `enable_access_logging` | Enable S3 access logging | `bool` | `false` | no |
| `logging_target_bucket` | Target bucket for access logs | `string` | `""` | no |
| `enable_cors` | Enable CORS | `bool` | `false` | no |
| `cors_rules` | List of CORS rules | `list(object)` | `[]` | no |
| `enable_object_lock` | Enable Object Lock | `bool` | `false` | no |
| `enable_website` | Enable static website hosting | `bool` | `false` | no |
| `enable_replication` | Enable cross-region replication | `bool` | `false` | no |
| `tags` | Common tags to apply to all resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| `bucket_id` | The name of the S3 bucket |
| `bucket_arn` | The ARN of the S3 bucket |
| `bucket_domain_name` | The bucket region-specific domain name |
| `bucket_regional_domain_name` | The bucket region-specific domain name |
| `bucket_hosted_zone_id` | The Route 53 Hosted Zone ID |
| `website_endpoint` | The website endpoint URL (if enabled) |
| `bucket_usage_info` | Map containing various S3 URIs and endpoints |

## Requirements

| Name | Version |
|------|---------|
| `terraform` | `>= 1.0` |
| `aws` | `>= 5.0` |
