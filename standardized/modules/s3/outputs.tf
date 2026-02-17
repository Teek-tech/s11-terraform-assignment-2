################################################################################
# Bucket Outputs
################################################################################

output "bucket_id" {
  description = "The name of the S3 bucket"
  value       = aws_s3_bucket.main.id
}

output "bucket_arn" {
  description = "The ARN of the S3 bucket"
  value       = aws_s3_bucket.main.arn
}

output "bucket_region" {
  description = "The AWS region the bucket resides in"
  value       = aws_s3_bucket.main.region
}

output "bucket_domain_name" {
  description = "The bucket region-specific domain name"
  value       = aws_s3_bucket.main.bucket_regional_domain_name
}

output "bucket_hosted_zone_id" {
  description = "The Route 53 Hosted Zone ID of the bucket's region"
  value       = aws_s3_bucket.main.hosted_zone_id
}

################################################################################
# Bucket Configuration Outputs
################################################################################

output "bucket_acl" {
  description = "The ACL of the bucket"
  value       = aws_s3_bucket_acl.main.acl
}

output "bucket_versioning_enabled" {
  description = "Whether versioning is enabled on the bucket"
  value       = var.enable_versioning
}

output "bucket_encryption_enabled" {
  description = "Whether encryption is enabled on the bucket"
  value       = var.enable_encryption
}

output "bucket_encryption_type" {
  description = "The encryption type used (AES256 or KMS)"
  value       = var.enable_encryption ? var.encryption_type : null
}

output "bucket_mfa_delete_enabled" {
  description = "Whether MFA Delete is enabled"
  value       = var.enable_mfa_delete
}

output "bucket_force_ssl_enabled" {
  description = "Whether SSL/TLS is enforced"
  value       = var.force_ssl
}

output "bucket_public_access_blocked" {
  description = "Whether public access is blocked"
  value       = var.block_public_access
}

output "bucket_access_logging_enabled" {
  description = "Whether access logging is enabled"
  value       = var.enable_access_logging
}

output "bucket_cors_enabled" {
  description = "Whether CORS is configured"
  value       = var.enable_cors
}

output "bucket_website_enabled" {
  description = "Whether website hosting is enabled"
  value       = var.enable_website
}

output "bucket_transfer_acceleration_enabled" {
  description = "Whether transfer acceleration is enabled"
  value       = var.enable_transfer_acceleration
}

output "bucket_requester_pays_enabled" {
  description = "Whether requester pays is enabled"
  value       = var.enable_requester_pays
}

output "bucket_object_lock_enabled" {
  description = "Whether Object Lock is enabled"
  value       = var.enable_object_lock
}

output "bucket_intelligent_tiering_enabled" {
  description = "Whether Intelligent-Tiering is enabled"
  value       = var.enable_intelligent_tiering
}

output "bucket_request_metrics_enabled" {
  description = "Whether request metrics are enabled"
  value       = var.enable_request_metrics
}

output "bucket_inventory_enabled" {
  description = "Whether inventory is configured"
  value       = var.enable_inventory
}

output "bucket_replication_enabled" {
  description = "Whether replication is enabled"
  value       = var.enable_replication
}

################################################################################
# Website Configuration Outputs
################################################################################

output "website_domain" {
  description = "Website endpoint for the bucket"
  value       = var.enable_website ? aws_s3_bucket_website_configuration.main[0].website_domain : null
}

output "website_endpoint" {
  description = "Website endpoint URL"
  value       = var.enable_website ? "http://${aws_s3_bucket_website_configuration.main[0].website_domain}" : null
}

################################################################################
# Transfer Acceleration Outputs
################################################################################

output "transfer_acceleration_domain_name" {
  description = "Transfer acceleration domain name"
  value       = var.enable_transfer_acceleration ? "${aws_s3_bucket.main.id}.s3-accelerate.amazonaws.com" : null
}

################################################################################
# Bucket Policy Outputs
################################################################################

output "bucket_policy_exists" {
  description = "Whether a custom bucket policy is attached"
  value       = var.bucket_policy != "" || var.force_ssl
}

################################################################################
# Object Ownership Outputs
################################################################################

output "object_ownership" {
  description = "Object ownership control setting"
  value       = aws_s3_bucket_ownership_controls.main.rule[0].object_ownership
}

################################################################################
# Logging Configuration Outputs
################################################################################

output "logging_target_bucket" {
  description = "Target bucket for access logs"
  value       = var.enable_access_logging ? var.logging_target_bucket : null
}

output "logging_prefix" {
  description = "Prefix for access logs"
  value       = var.enable_access_logging ? var.logging_prefix : null
}

################################################################################
# Lifecycle Configuration Outputs
################################################################################

output "lifecycle_rules_count" {
  description = "Number of lifecycle rules configured"
  value       = length(var.lifecycle_rules)
}

output "lifecycle_rules" {
  description = "Lifecycle rules configured for the bucket"
  value       = var.lifecycle_rules
}

################################################################################
# CORS Configuration Outputs
################################################################################

output "cors_rules" {
  description = "CORS rules configured for the bucket"
  value       = var.enable_cors ? var.cors_rules : []
}

################################################################################
# Object Lock Configuration Outputs
################################################################################

output "object_lock_mode" {
  description = "Object Lock retention mode"
  value       = var.enable_object_lock ? var.object_lock_mode : null
}

output "object_lock_retention_days" {
  description = "Default Object Lock retention days"
  value       = var.enable_object_lock ? var.object_lock_retention_days : null
}

################################################################################
# Intelligent-Tiering Configuration Outputs
################################################################################

output "intelligent_tiering_archive_days" {
  description = "Days before moving to Archive Access tier"
  value       = var.enable_intelligent_tiering ? var.intelligent_tiering_archive_days : null
}

output "intelligent_tiering_deep_archive_days" {
  description = "Days before moving to Deep Archive tier"
  value       = var.enable_intelligent_tiering ? var.intelligent_tiering_deep_archive_days : null
}

################################################################################
# Inventory Configuration Outputs
################################################################################

output "inventory_destination_bucket" {
  description = "Destination bucket for inventory reports"
  value       = var.enable_inventory ? var.inventory_destination_bucket : null
}

output "inventory_frequency" {
  description = "Frequency of inventory reports"
  value       = var.enable_inventory ? var.inventory_frequency : null
}

output "inventory_optional_fields" {
  description = "Optional fields included in inventory"
  value       = var.inventory_optional_fields
}

################################################################################
# Replication Configuration Outputs
################################################################################

output "replication_destination_bucket" {
  description = "Destination bucket for replication"
  value       = var.enable_replication ? var.replication_destination_bucket : null
}

output "replication_role_arn" {
  description = "IAM role ARN for replication"
  value       = var.enable_replication ? var.replication_role_arn : null
}

output "replication_rules_count" {
  description = "Number of replication rules configured"
  value       = length(var.replication_rules)
}

################################################################################
# Access Configuration Summary
################################################################################

output "public_access_block_configuration" {
  description = "Public access block configuration"
  value = {
    block_public_acls       = aws_s3_bucket_public_access_block.main.block_public_acls
    block_public_policy     = aws_s3_bucket_public_access_block.main.block_public_policy
    ignore_public_acls      = aws_s3_bucket_public_access_block.main.ignore_public_acls
    restrict_public_buckets = aws_s3_bucket_public_access_block.main.restrict_public_buckets
  }
}

################################################################################
# Encryption Configuration Summary
################################################################################

output "encryption_configuration" {
  description = "Encryption configuration summary"
  value = var.enable_encryption ? {
    enabled         = true
    type            = var.encryption_type
    kms_key_id      = var.encryption_type == "KMS" ? var.kms_key_id : "AWS Managed"
    bucket_key_enabled = var.bucket_key_enabled
  } : {
    enabled = false
  }
}

################################################################################
# Bucket Summary
################################################################################

output "bucket_summary" {
  description = "Comprehensive summary of bucket configuration"
  value = {
    name                        = aws_s3_bucket.main.id
    arn                         = aws_s3_bucket.main.arn
    region                      = aws_s3_bucket.main.region
    acl                         = aws_s3_bucket_acl.main.acl
    versioning_enabled          = var.enable_versioning
    mfa_delete_enabled          = var.enable_mfa_delete
    encryption_enabled          = var.enable_encryption
    encryption_type             = var.enable_encryption ? var.encryption_type : null
    access_logging_enabled      = var.enable_access_logging
    cors_enabled                = var.enable_cors
    website_enabled             = var.enable_website
    object_lock_enabled         = var.enable_object_lock
    intelligent_tiering_enabled = var.enable_intelligent_tiering
    transfer_acceleration_enabled = var.enable_transfer_acceleration
    requester_pays_enabled      = var.enable_requester_pays
    replication_enabled         = var.enable_replication
    inventory_enabled           = var.enable_inventory
    request_metrics_enabled     = var.enable_request_metrics
    lifecycle_rules_count       = length(var.lifecycle_rules)
    public_access_blocked       = var.block_public_access
    force_ssl                   = var.force_ssl
    object_ownership            = var.object_ownership
    regional_domain_name        = aws_s3_bucket.main.bucket_regional_domain_name
    hosted_zone_id              = aws_s3_bucket.main.hosted_zone_id
  }
}

################################################################################
# Bucket Usage Information
################################################################################

output "bucket_usage_info" {
  description = "Information for accessing and using the bucket"
  value = {
    s3_uri                = "s3://${aws_s3_bucket.main.id}"
    https_endpoint        = "https://${aws_s3_bucket.main.id}.s3.${aws_s3_bucket.main.region}.amazonaws.com"
    virtual_hosted_style  = "https://${aws_s3_bucket.main.id}.s3.${aws_s3_bucket.main.region}.amazonaws.com"
    path_style            = "https://s3.${aws_s3_bucket.main.region}.amazonaws.com/${aws_s3_bucket.main.id}"
    transfer_acceleration = var.enable_transfer_acceleration ? "https://${aws_s3_bucket.main.id}.s3-accelerate.amazonaws.com" : null
    website_url           = var.enable_website ? "http://${aws_s3_bucket_website_configuration.main[0].website_domain}" : null
  }
}
