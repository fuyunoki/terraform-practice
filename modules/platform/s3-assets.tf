# =============================================================================
# アプリ本体が使う S3
#   実体は platform_env 側にしか作らない（xl 系は msdev のものを共有して使う）。
#   バケット名を platform_prefix で組んでいるのはそのため。
# =============================================================================

resource "aws_s3_bucket" "assets" {
  count = var.is_platform_resource ? 1 : 0

  bucket = "${local.platform_prefix}-assets"
}

resource "aws_s3_bucket_public_access_block" "assets" {
  count = var.is_platform_resource ? 1 : 0

  bucket                  = aws_s3_bucket.assets[0].id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "assets" {
  count = var.is_platform_resource ? 1 : 0

  bucket = aws_s3_bucket.assets[0].id

  versioning_configuration {
    status = "Enabled"
  }
}

# CloudFront / ALB のアクセスログ置き場
resource "aws_s3_bucket" "logs" {
  count = var.is_platform_resource ? 1 : 0

  bucket = "${local.platform_prefix}-logs"
}

resource "aws_s3_bucket_lifecycle_configuration" "logs" {
  count = var.is_platform_resource ? 1 : 0

  bucket = aws_s3_bucket.logs[0].id

  rule {
    id     = "archive-audit-log"
    status = var.enable_audit_log_archive ? "Enabled" : "Disabled"

    filter {
      prefix = "audit/"
    }

    transition {
      days          = 90
      storage_class = "GLACIER"
    }

    expiration {
      days = var.audit_log_retention_days
    }
  }
}

# NOTE: assets バケットは CloudFront からのみ読ませる。
data "aws_iam_policy_document" "assets" {
  count = var.is_platform_resource ? 1 : 0

  statement {
    sid    = "AllowCloudFrontRead"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.assets[0].arn}/*"]

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.main.arn]
    }
  }
}

resource "aws_s3_bucket_policy" "assets" {
  count = var.is_platform_resource ? 1 : 0

  bucket = aws_s3_bucket.assets[0].id
  policy = data.aws_iam_policy_document.assets[0].json
}
