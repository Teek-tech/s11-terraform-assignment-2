################################################################################
# Data Sources
################################################################################

data "aws_caller_identity" "current" {}

################################################################################
# S3 Bucket
################################################################################

resource "aws_s3_bucket" "main" {
  bucket = var.bucket_name

  tags = merge(
    var.tags,
    var.bucket_tags,
    {
      Name        = var.bucket_name
      Environment = var.environment
    }
  )
}

################################################################################
# Bucket ACL
################################################################################

resource "aws_s3_bucket_acl" "main" {
  bucket = aws_s3_bucket.main.id
  acl    = var.acl

  depends_on = [aws_s3_bucket_public_access_block.main]
}

################################################################################
# Public Access Block
################################################################################

resource "aws_s3_bucket_public_access_block" "main" {
  bucket = aws_s3_bucket.main.id

  block_public_acls       = var.block_public_acls
  block_public_policy     = var.block_public_policy
  ignore_public_acls      = var.ignore_public_acls
  restrict_public_buckets = var.restrict_public_buckets
}

################################################################################
# Versioning
################################################################################

resource "aws_s3_bucket_versioning" "main" {
  bucket = aws_s3_bucket.main.id

  versioning_configuration {
    status     = var.enable_versioning ? "Enabled" : "Suspended"
    mfa_delete = var.enable_mfa_delete ? "Enabled" : "Disabled"
  }

  depends_on = [aws_s3_bucket.main]
}

################################################################################
# Server-Side Encryption
################################################################################

resource "aws_s3_bucket_server_side_encryption_configuration" "main" {
  count  = var.enable_encryption ? 1 : 0
  bucket = aws_s3_bucket.main.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm      = var.encryption_type
      kms_master_key_id  = var.encryption_type == "KMS" ? var.kms_key_id : null
    }
    bucket_key_enabled = var.bucket_key_enabled
  }

  depends_on = [aws_s3_bucket.main]
}

################################################################################
# Access Logging
################################################################################

resource "aws_s3_bucket_logging" "main" {
  count  = var.enable_access_logging ? 1 : 0
  bucket = aws_s3_bucket.main.id

  target_bucket = var.logging_target_bucket
  target_prefix = var.logging_prefix

  depends_on = [aws_s3_bucket.main]
}

################################################################################
# Bucket Policy
################################################################################

resource "aws_s3_bucket_policy" "main" {
  count  = var.bucket_policy != "" ? 1 : 0
  bucket = aws_s3_bucket.main.id
  policy = var.bucket_policy

  depends_on = [aws_s3_bucket_public_access_block.main]
}

################################################################################
# Force SSL/TLS
################################################################################

resource "aws_s3_bucket_policy" "force_ssl" {
  count  = var.force_ssl ? 1 : 0
  bucket = aws_s3_bucket.main.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "DenyInsecureTransport"
        Effect = "Deny"
        Principal = "*"
        Action = "s3:*"
        Resource = [
          aws_s3_bucket.main.arn,
          "${aws_s3_bucket.main.arn}/*"
        ]
        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      }
    ]
  })

  depends_on = [aws_s3_bucket_public_access_block.main]
}

################################################################################
# CORS Configuration
################################################################################

resource "aws_s3_bucket_cors_configuration" "main" {
  count  = var.enable_cors ? 1 : 0
  bucket = aws_s3_bucket.main.id

  dynamic "cors_rule" {
    for_each = var.cors_rules
    content {
      allowed_headers = cors_rule.value.allowed_headers
      allowed_methods = cors_rule.value.allowed_methods
      allowed_origins = cors_rule.value.allowed_origins
      expose_headers  = cors_rule.value.expose_headers
      max_age_seconds = cors_rule.value.max_age_seconds
    }
  }

  depends_on = [aws_s3_bucket.main]
}

################################################################################
# Lifecycle Configuration
################################################################################

resource "aws_s3_bucket_lifecycle_configuration" "main" {
  count  = length(var.lifecycle_rules) > 0 ? 1 : 0
  bucket = aws_s3_bucket.main.id

  dynamic "rule" {
    for_each = var.lifecycle_rules
    content {
      id     = rule.value.id
      status = rule.value.enabled ? "Enabled" : "Disabled"

      filter {
        and {
          prefix = rule.value.prefix != "" ? rule.value.prefix : null
          tags   = length(rule.value.tags) > 0 ? rule.value.tags : null
        }
      }

      # Expiration
      dynamic "expiration" {
        for_each = rule.value.expiration_days != null || rule.value.expiration_date != null ? [1] : []
        content {
          days                         = rule.value.expiration_days
          date                         = rule.value.expiration_date
          expired_object_delete_marker = rule.value.expiration_expired_object_versions
        }
      }

      # Transitions
      dynamic "transition" {
        for_each = rule.value.transitions
        content {
          days          = transition.value.days
          date          = transition.value.date
          storage_class = transition.value.storage_class
        }
      }

      # Noncurrent version expiration
      dynamic "noncurrent_version_expiration" {
        for_each = rule.value.noncurrent_version_expiration_days != null ? [1] : []
        content {
          noncurrent_days = rule.value.noncurrent_version_expiration_days
        }
      }

      # Noncurrent version transitions
      dynamic "noncurrent_version_transition" {
        for_each = rule.value.noncurrent_version_transitions
        content {
          noncurrent_days = noncurrent_version_transition.value.noncurrent_days
          storage_class   = noncurrent_version_transition.value.storage_class
        }
      }

      # Abort incomplete multipart uploads
      dynamic "abort_incomplete_multipart_upload" {
        for_each = rule.value.abort_incomplete_multipart_upload_days != null ? [1] : []
        content {
          days_after_initiation = rule.value.abort_incomplete_multipart_upload_days
        }
      }
    }
  }

  depends_on = [aws_s3_bucket.main]
}

################################################################################
# Object Lock Configuration
################################################################################

resource "aws_s3_bucket_object_lock_configuration" "main" {
  count  = var.enable_object_lock ? 1 : 0
  bucket = aws_s3_bucket.main.id

  rule {
    default_retention {
      mode = var.object_lock_mode
      days = var.object_lock_retention_days
    }
  }

  depends_on = [aws_s3_bucket.main]
}

################################################################################
# Website Configuration
################################################################################

resource "aws_s3_bucket_website_configuration" "main" {
  count  = var.enable_website ? 1 : 0
  bucket = aws_s3_bucket.main.id

  index_document {
    suffix = var.website_index_document
  }

  error_document {
    key = var.website_error_document
  }

  dynamic "routing_rule" {
    for_each = var.website_routing_rules != "" ? [jsondecode(var.website_routing_rules)] : []
    content {
      condition {
        http_error_code_returned_equals = routing_rule.value.condition.http_error_code_returned_equals
        key_prefix_equals               = try(routing_rule.value.condition.key_prefix_equals, null)
      }
      redirect {
        host_name               = routing_rule.value.redirect.host_name
        http_redirect_code      = try(routing_rule.value.redirect.http_redirect_code, null)
        protocol                = try(routing_rule.value.redirect.protocol, null)
        replace_key_prefix_with = try(routing_rule.value.redirect.replace_key_prefix_with, null)
        replace_key_with        = try(routing_rule.value.redirect.replace_key_with, null)
      }
    }
  }

  depends_on = [aws_s3_bucket.main]
}

################################################################################
# Object Ownership
################################################################################

resource "aws_s3_bucket_ownership_controls" "main" {
  bucket = aws_s3_bucket.main.id

  rule {
    object_ownership = var.object_ownership
  }

  depends_on = [aws_s3_bucket.main]
}

################################################################################
# Transfer Acceleration
################################################################################

resource "aws_s3_bucket_accelerate_configuration" "main" {
  count  = var.enable_transfer_acceleration ? 1 : 0
  bucket = aws_s3_bucket.main.id
  status = "Enabled"

  depends_on = [aws_s3_bucket.main]
}

################################################################################
# Request Payment
################################################################################

resource "aws_s3_bucket_request_payment_configuration" "main" {
  count  = var.enable_requester_pays ? 1 : 0
  bucket = aws_s3_bucket.main.id

  payer = "Requester"

  depends_on = [aws_s3_bucket.main]
}

################################################################################
# Intelligent-Tiering Configuration
################################################################################

resource "aws_s3_bucket_intelligent_tiering_configuration" "main" {
  count  = var.enable_intelligent_tiering ? 1 : 0
  bucket = aws_s3_bucket.main.id
  name   = "${var.bucket_name}-intelligent-tiering"

  tiering {
    access_tier = "ARCHIVE_ACCESS"
    days        = var.intelligent_tiering_archive_days
  }

  tiering {
    access_tier = "DEEP_ARCHIVE_ACCESS"
    days        = var.intelligent_tiering_deep_archive_days
  }

  depends_on = [aws_s3_bucket.main]
}

################################################################################
# Request Metrics
################################################################################

resource "aws_s3_bucket_metric" "entire_bucket" {
  count  = var.enable_request_metrics ? 1 : 0
  bucket = aws_s3_bucket.main.id
  name   = "${var.bucket_name}-entire-bucket"

  depends_on = [aws_s3_bucket.main]
}

################################################################################
# Inventory Configuration
################################################################################

resource "aws_s3_bucket_inventory" "main" {
  count  = var.enable_inventory ? 1 : 0
  bucket = aws_s3_bucket.main.id
  name   = "${var.bucket_name}-inventory"

  included_object_versions = "All"

  schedule {
    frequency = var.inventory_frequency
  }

  destination {
    bucket {
      format           = "ORC"
      bucket_arn       = "arn:aws:s3:::${var.inventory_destination_bucket}"
      prefix           = "inventory/"
      account_id       = data.aws_caller_identity.current.account_id

      dynamic "encryption" {
        for_each = var.inventory_encryption_key_id != "" ? [1] : []
        content {
          sse_kms {
            key_id = var.inventory_encryption_key_id
          }
        }
      }
    }
  }

  optional_fields = var.inventory_optional_fields

  depends_on = [aws_s3_bucket.main]
}


################################################################################
# Replication Configuration
################################################################################

resource "aws_s3_bucket_replication_configuration" "main" {
  count  = var.enable_replication ? 1 : 0
  bucket = aws_s3_bucket.main.id
  role   = var.replication_role_arn

  dynamic "rule" {
    for_each = var.replication_rules
    content {
      id       = rule.value.id
      status   = rule.value.status
      priority = rule.value.priority

      filter {
        and {
          prefix = rule.value.prefix != "" ? rule.value.prefix : null
          tags   = try(rule.value.filter_and.tags, null)
        }
      }

      destination {
        bucket        = rule.value.destination.bucket
        storage_class = try(rule.value.destination.storage_class, null)
        account       = try(rule.value.destination.account, null)

        dynamic "replication_time" {
          for_each = rule.value.destination.replication_time ? [1] : []
          content {
            status = "Enabled"
            time {
              minutes = 15
            }
          }
        }

        dynamic "metrics" {
          for_each = rule.value.destination.metrics ? [1] : []
          content {
            status = "Enabled"
            event_threshold {
              minutes = 15
            }
          }
        }
      }

      delete_marker_replication {
        status = rule.value.delete_marker_replication ? "Enabled" : "Disabled"
      }
    }
  }

  depends_on = [aws_s3_bucket_versioning.main]
}
