locals {
  environment        = terraform.workspace
  bucket_name        = lookup(var.bucket_name, local.environment, null)
  ai_bucket_name     = lookup(var.ai_bucket_name, local.environment, null)
  versioning_enabled = lookup(var.versioning_enabled, local.environment, false)
  expiration_days    = lookup(var.expiration_days, local.environment, null)
}

resource "aws_s3_bucket" "main" {
  bucket        = local.bucket_name
  force_destroy = false

  tags = {
    Name = local.bucket_name
  }

  lifecycle {
    precondition {
      condition     = contains(keys(var.bucket_name), local.environment) && contains(keys(var.versioning_enabled), local.environment) && contains(keys(var.expiration_days), local.environment) && contains(keys(var.ai_bucket_name), local.environment)
      error_message = "Workspace '${local.environment}' is not supported. Select one of: dev, stg, prd."
    }
  }
}

resource "aws_s3_bucket_public_access_block" "main" {
  bucket = aws_s3_bucket.main.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "main" {
  bucket = aws_s3_bucket.main.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "main" {
  bucket = aws_s3_bucket.main.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "main" {
  bucket = aws_s3_bucket.main.id

  versioning_configuration {
    status = local.versioning_enabled ? "Enabled" : "Disabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "main" {
  bucket = aws_s3_bucket.main.id

  dynamic "rule" {
    for_each = local.expiration_days == null ? [] : [local.expiration_days]

    content {
      id     = "expire-objects"
      status = "Enabled"

      filter {}

      expiration {
        days = rule.value
      }
    }
  }

  rule {
    id     = "abort-incomplete-multipart-uploads"
    status = "Enabled"

    filter {}

    abort_incomplete_multipart_upload {
      days_after_initiation = var.abort_incomplete_multipart_upload_days
    }
  }
}

data "aws_iam_policy_document" "enforce_tls" {
  statement {
    sid     = "DenyInsecureTransport"
    effect  = "Deny"
    actions = ["s3:*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    resources = [
      aws_s3_bucket.main.arn,
      "${aws_s3_bucket.main.arn}/*",
    ]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "main" {
  bucket = aws_s3_bucket.main.id
  policy = data.aws_iam_policy_document.enforce_tls.json

  depends_on = [aws_s3_bucket_public_access_block.main]
}

module "ai_bucket" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.18.0"

  bucket        = local.ai_bucket_name
  force_destroy = true

  # Private bucket baseline
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  control_object_ownership = true
  object_ownership         = "BucketOwnerEnforced"

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
    }
  }

  attach_deny_insecure_transport_policy = true

  # No retention policy and no lifecycle/deletion policy
  object_lock_enabled = false
  versioning          = {}
  lifecycle_rule      = []

  tags = {
    Name = local.ai_bucket_name
  }

  depends_on = [aws_s3_bucket.main]
}
