locals {
  name_prefix = "${var.service_name}-${var.account_name}"
}

resource "aws_guardduty_detector" "main" {
  enable                       = true
  finding_publishing_frequency = "SIX_HOURS"
}

# NOTE: 検知結果の長期保管は本番アカウントのみ。開発アカウントでは S3 課金が無駄になるため。
resource "aws_s3_bucket" "guardduty_findings" {
  count = var.enable_guardduty_export ? 1 : 0

  bucket = "${local.name_prefix}-guardduty-findings"
}

resource "aws_s3_bucket_public_access_block" "guardduty_findings" {
  count = var.enable_guardduty_export ? 1 : 0

  bucket                  = aws_s3_bucket.guardduty_findings[0].id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_securityhub_account" "main" {
  count = var.enable_securityhub ? 1 : 0
}
