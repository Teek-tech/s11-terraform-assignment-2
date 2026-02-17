################################################################################
# Naming and Basic Configuration
################################################################################

# Bucket name (must be globally unique across AWS)
# S3 bucket names must be between 3 and 63 characters
# Can only contain lowercase letters, numbers, and hyphens
# Cannot start or end with a hyphen
# Cannot be an IP address format
variable "bucket_name" {
  description = "Name of the S3 bucket (must be globally unique)"
  type        = string

  validation {
    condition     = length(var.bucket_name) >= 3 && length(var.bucket_name) <= 63
    error_message = "Bucket name must be between 3 and 63 characters."
  }

  validation {
    condition     = can(regex("^[a-z0-9.-]+$", var.bucket_name))
    error_message = "Bucket name can only contain lowercase letters, numbers, periods, and hyphens."
  }
}

# Environment designation (e.g., dev, staging, prod)
# Used for resource identification and cost tracking
variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
}

# Project or application name for tagging
variable "project" {
  description = "Project or application name"
  type        = string
  default     = ""
}

################################################################################
# Access Control
################################################################################

# Block all public access to the bucket
# Recommended for most use cases (compliance requirement)
# When true, prevents accidental public exposure
variable "block_public_access" {
  description = "Block all public access to the bucket"
  type        = bool
  default     = true
}

# Canned ACL for bucket access control
# - 'private': Only bucket owner has full control
# - 'public-read': Anyone can read objects
# - 'public-read-write': Anyone can read and write objects
# - 'authenticated-read': Authenticated AWS users can read
# - 'bucket-owner-read': Bucket owner can read
# - 'bucket-owner-full-control': Bucket owner has full control
# - 'log-delivery-write': CloudFront logs can be written
variable "acl" {
  description = "Canned ACL for the bucket"
  type        = string
  default     = "private"

  validation {
    condition     = contains(["private", "public-read", "public-read-write", "authenticated-read", "bucket-owner-read", "bucket-owner-full-control", "log-delivery-write"], var.acl)
    error_message = "ACL must be one of: private, public-read, public-read-write, authenticated-read, bucket-owner-read, bucket-owner-full-control, log-delivery-write."
  }
}

# Force SSL/TLS for all bucket operations
# Requires all connections to use HTTPS
variable "force_ssl" {
  description = "Force SSL/TLS for all bucket operations"
  type        = bool
  default     = true
}

# Bucket policy as JSON string
# Allows fine-grained access control
variable "bucket_policy" {
  description = "Bucket policy as JSON string"
  type        = string
  default     = ""
}

################################################################################
# Versioning and Lifecycle
################################################################################

# Enable object versioning
# Keeps multiple versions of objects for recovery
# Increases storage costs but provides protection
variable "enable_versioning" {
  description = "Enable object versioning"
  type        = bool
  default     = false
}

# Enable MFA Delete protection
# Requires MFA for permanent deletion of objects
# Only possible when versioning is enabled
variable "enable_mfa_delete" {
  description = "Enable MFA Delete protection (requires versioning)"
  type        = bool
  default     = false
}

# Lifecycle rules for object management
# Transition to different storage classes or expire objects
variable "lifecycle_rules" {
  description = "Lifecycle rules for object management"
  type = list(object({
    id      = string
    enabled = bool
    prefix  = optional(string, "")
    tags    = optional(map(string), {})

    # Expiration
    expiration_days                    = optional(number, null)
    expiration_date                    = optional(string, null)
    expiration_expired_object_versions = optional(bool, false)

    # Transitions
    transitions = optional(list(object({
      days          = optional(number, null)
      date          = optional(string, null)
      storage_class = string
    })), [])

    # Noncurrent version expiration
    noncurrent_version_expiration_days = optional(number, null)

    # Noncurrent version transitions
    noncurrent_version_transitions = optional(list(object({
      noncurrent_days = number
      storage_class   = string
    })), [])

    # Abort incomplete multipart uploads
    abort_incomplete_multipart_upload_days = optional(number, null)
  }))
  default = []
}

################################################################################
# Encryption
################################################################################

# Enable server-side encryption
# Protects objects at rest
variable "enable_encryption" {
  description = "Enable server-side encryption"
  type        = bool
  default     = true
}

# Encryption type
# - 'AES256': S3-managed encryption (default)
# - 'KMS': AWS KMS managed encryption (more control)
variable "encryption_type" {
  description = "Server-side encryption type (AES256 or KMS)"
  type        = string
  default     = "AES256"

  validation {
    condition     = contains(["AES256", "KMS"], var.encryption_type)
    error_message = "Encryption type must be 'AES256' or 'KMS'."
  }
}

# KMS key ID for encryption (if using KMS)
# If empty, AWS managed key is used
variable "kms_key_id" {
  description = "KMS key ID for encryption (required if encryption_type is KMS)"
  type        = string
  default     = ""
}

# Encryption algorithm to use with KMS
variable "bucket_key_enabled" {
  description = "Enable S3 Bucket Key for KMS encryption (reduces KMS API calls)"
  type        = bool
  default     = true
}

################################################################################
# Logging
################################################################################

# Enable access logging
# Logs all requests to the bucket
# Useful for security auditing and troubleshooting
variable "enable_access_logging" {
  description = "Enable S3 access logging"
  type        = bool
  default     = false
}

# Target bucket for access logs
# Must be in the same region
variable "logging_target_bucket" {
  description = "Target bucket for access logs"
  type        = string
  default     = ""
}

# Prefix for access logs in target bucket
variable "logging_prefix" {
  description = "Prefix for access logs"
  type        = string
  default     = "logs/"
}

################################################################################
# CORS Configuration
################################################################################

# Enable CORS for the bucket
# Allows cross-origin requests from web applications
variable "enable_cors" {
  description = "Enable CORS for the bucket"
  type        = bool
  default     = false
}

# CORS rules
# Specifies allowed origins, methods, and headers
variable "cors_rules" {
  description = "CORS rules for the bucket"
  type = list(object({
    allowed_headers = optional(list(string), ["*"])
    allowed_methods = list(string)
    allowed_origins = list(string)
    expose_headers  = optional(list(string), [])
    max_age_seconds = optional(number, 3000)
  }))
  default = []
}

################################################################################
# Object Lock
################################################################################

# Enable Object Lock
# Prevents object deletion or modification for a retention period
# Useful for compliance requirements (WORM - Write Once Read Many)
variable "enable_object_lock" {
  description = "Enable Object Lock for compliance"
  type        = bool
  default     = false
}

# Object Lock retention mode
# - 'GOVERNANCE': Can be modified/deleted by authorized users
# - 'COMPLIANCE': Cannot be modified/deleted by anyone
variable "object_lock_mode" {
  description = "Object Lock retention mode (GOVERNANCE or COMPLIANCE)"
  type        = string
  default     = "GOVERNANCE"

  validation {
    condition     = contains(["GOVERNANCE", "COMPLIANCE"], var.object_lock_mode)
    error_message = "Object Lock mode must be 'GOVERNANCE' or 'COMPLIANCE'."
  }
}

# Default retention days for Object Lock
variable "object_lock_retention_days" {
  description = "Default retention days for Object Lock"
  type        = number
  default     = 365

  validation {
    condition     = var.object_lock_retention_days > 0
    error_message = "Object Lock retention days must be greater than 0."
  }
}

################################################################################
# Public Access Configuration
################################################################################

# Block public ACLs
# Prevents new public ACLs from being created
variable "block_public_acls" {
  description = "Block new public ACLs"
  type        = bool
  default     = true
}

# Block public policies
# Prevents new public bucket policies
variable "block_public_policy" {
  description = "Block new public bucket policies"
  type        = bool
  default     = true
}

# Ignore existing public ACLs
# Treats existing public ACLs as private
variable "ignore_public_acls" {
  description = "Ignore existing public ACLs"
  type        = bool
  default     = true
}

# Restrict public bucket access
# Restricts access to the bucket and its objects
variable "restrict_public_buckets" {
  description = "Restrict public bucket access"
  type        = bool
  default     = true
}

################################################################################
# Website Configuration
################################################################################

# Enable website hosting
# Serves static content from the bucket
variable "enable_website" {
  description = "Enable S3 website hosting"
  type        = bool
  default     = false
}

# Index document
# File served when accessing the bucket root
variable "website_index_document" {
  description = "Index document for website hosting"
  type        = string
  default     = "index.html"
}

# Error document
# File served when object not found (404)
variable "website_error_document" {
  description = "Error document for website hosting"
  type        = string
  default     = "error.html"
}

# Routing rules for website
# Redirects and conditional routing
variable "website_routing_rules" {
  description = "Routing rules for website hosting"
  type        = string
  default     = ""
}

################################################################################
# Replication
################################################################################

# Enable replication
# Copies objects to another bucket
# Useful for disaster recovery and compliance
variable "enable_replication" {
  description = "Enable bucket replication"
  type        = bool
  default     = false
}

# Replication role ARN
# IAM role with permissions to replicate objects
variable "replication_role_arn" {
  description = "IAM role ARN for replication"
  type        = string
  default     = ""
}

# Destination bucket ARN
# Where objects will be replicated
variable "replication_destination_bucket" {
  description = "Destination bucket ARN for replication"
  type        = string
  default     = ""
}

# Replication rules
# Specifies what objects to replicate
variable "replication_rules" {
  description = "Replication rules"
  type = list(object({
    id       = string
    status   = string
    priority = optional(number, 1)
    prefix   = optional(string, "")
    tags     = optional(map(string), {})

    filter_and = optional(object({
      prefix = optional(string)
      tags   = optional(map(string))
    }))

    destination = object({
      bucket              = string
      replication_time    = optional(bool, false)
      metrics             = optional(bool, false)
      storage_class       = optional(string)
      account             = optional(string)
      access_control      = optional(string)
    })

    delete_marker_replication = optional(bool, false)
  }))
  default = []
}

################################################################################
# Intelligent-Tiering
################################################################################

# Enable Intelligent-Tiering
# Automatically moves objects between access tiers
variable "enable_intelligent_tiering" {
  description = "Enable S3 Intelligent-Tiering"
  type        = bool
  default     = false
}

# Intelligent-Tiering archive days
# Days before moving to Archive Access tier
variable "intelligent_tiering_archive_days" {
  description = "Days before moving to Archive Access tier (90-730)"
  type        = number
  default     = 90

  validation {
    condition     = var.intelligent_tiering_archive_days >= 90 && var.intelligent_tiering_archive_days <= 730
    error_message = "Archive days must be between 90 and 730."
  }
}

# Intelligent-Tiering deep archive days
# Days before moving to Deep Archive tier
variable "intelligent_tiering_deep_archive_days" {
  description = "Days before moving to Deep Archive tier (180-730)"
  type        = number
  default     = 180

  validation {
    condition     = var.intelligent_tiering_deep_archive_days >= 180 && var.intelligent_tiering_deep_archive_days <= 730
    error_message = "Deep archive days must be between 180 and 730."
  }
}

################################################################################
# Request Metrics
################################################################################

# Enable request metrics
# Tracks detailed CloudWatch metrics
variable "enable_request_metrics" {
  description = "Enable S3 request metrics"
  type        = bool
  default     = false
}

################################################################################
# Inventory
################################################################################

# Enable inventory
# Generates reports of bucket contents
variable "enable_inventory" {
  description = "Enable S3 inventory"
  type        = bool
  default     = false
}

# Inventory destination bucket
variable "inventory_destination_bucket" {
  description = "Destination bucket for inventory reports"
  type        = string
  default     = ""
}

# Inventory frequency
# - 'Daily': Report generated daily
# - 'Weekly': Report generated weekly
variable "inventory_frequency" {
  description = "Inventory report frequency (Daily or Weekly)"
  type        = string
  default     = "Weekly"

  validation {
    condition     = contains(["Daily", "Weekly"], var.inventory_frequency)
    error_message = "Inventory frequency must be 'Daily' or 'Weekly'."
  }
}

# Inventory encryption KMS key ID
# Used to encrypt inventory reports (optional)
variable "inventory_encryption_key_id" {
  description = "KMS key ID for encrypting inventory reports"
  type        = string
  default     = ""
}

# Inventory optional fields
# Additional data to include in inventory
variable "inventory_optional_fields" {
  description = "Optional fields to include in inventory"
  type        = list(string)
  default     = ["Size", "LastModifiedDate", "StorageClass", "ETag"]
}

################################################################################
# Tagging
################################################################################

# Common tags for resource organization and billing
# Applied to all S3 resources
variable "tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}

# Bucket-specific tags
# Merged with common tags
variable "bucket_tags" {
  description = "Additional tags for the bucket"
  type        = map(string)
  default     = {}
}

################################################################################
# Ownership
################################################################################

# Object ownership preference
# - 'ObjectWriter': Uploader owns the object
# - 'BucketOwnerPreferred': Bucket owner prefers ownership
# - 'BucketOwnerEnforced': Bucket owner enforces ownership
variable "object_ownership" {
  description = "Object ownership control (ObjectWriter, BucketOwnerPreferred, or BucketOwnerEnforced)"
  type        = string
  default     = "ObjectWriter"

  validation {
    condition     = contains(["ObjectWriter", "BucketOwnerPreferred", "BucketOwnerEnforced"], var.object_ownership)
    error_message = "Object ownership must be 'ObjectWriter', 'BucketOwnerPreferred', or 'BucketOwnerEnforced'."
  }
}

################################################################################
# Transfer Acceleration
################################################################################

# Enable transfer acceleration
# Speeds up uploads using CloudFront
variable "enable_transfer_acceleration" {
  description = "Enable transfer acceleration"
  type        = bool
  default     = false
}

################################################################################
# Request Payment
################################################################################

# Enable requester pays
# Requester pays transfer costs
variable "enable_requester_pays" {
  description = "Enable requester pays"
  type        = bool
  default     = false
}
