# =============================================================================
# テナント検証用 S3 バケット
#
# ここが「リソース共有」と「フラグ制御」が同時に効いている代表例。
#   - is_platform_resource = false（xl 系）    -> そもそも作らない
#   - enable_sandbox_bucket = false（本番など）-> そもそも作らない
# 両方 true のときだけ作られる。
# =============================================================================

locals {
  create_sandbox_bucket = var.is_platform_resource && var.enable_sandbox_bucket

  # 借りる側（xl 系）も参照だけはできるよう、名前は platform_env 基準で組み立てる
  sandbox_bucket_name = "${local.platform_prefix}-tenant-sandbox"
}

resource "aws_s3_bucket" "tenant_sandbox" {
  count = local.create_sandbox_bucket ? 1 : 0

  bucket = local.sandbox_bucket_name
}

resource "aws_s3_bucket_public_access_block" "tenant_sandbox" {
  count = local.create_sandbox_bucket ? 1 : 0

  bucket                  = aws_s3_bucket.tenant_sandbox[0].id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "tenant_sandbox" {
  count = local.create_sandbox_bucket ? 1 : 0

  bucket = aws_s3_bucket.tenant_sandbox[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.kms_key_arn
    }
  }
}

# NOTE: 検証データを溜め続けないための自動削除。消えて困る環境（本番・準本番）では
#       envs/ 側から enable_ttl = false が渡ってくる。
resource "aws_s3_bucket_lifecycle_configuration" "tenant_sandbox" {
  count = local.create_sandbox_bucket && var.enable_ttl ? 1 : 0

  bucket = aws_s3_bucket.tenant_sandbox[0].id

  rule {
    id     = "expire-objects"
    status = "Enabled"

    filter {}

    expiration {
      days = var.ttl_days
    }
  }
}

# --- バケットポリシー ---------------------------------------------------------

data "aws_iam_policy_document" "tenant_sandbox" {
  count = local.create_sandbox_bucket ? 1 : 0

  statement {
    sid    = "DenyInsecureTransport"
    effect = "Deny"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = ["s3:*"]
    resources = [
      aws_s3_bucket.tenant_sandbox[0].arn,
      "${aws_s3_bucket.tenant_sandbox[0].arn}/*",
    ]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }

  # NOTE: 運用メンバーが検証データを出し入れするための許可。
  #       「どの環境で許可するか」はモジュールでは判断せず、envs/ 側のフラグで決める。
  dynamic "statement" {
    for_each = var.enable_operator_cp_access ? ["create"] : []
    content {
      sid    = "AllowOperatorListBucket"
      effect = "Allow"

      principals {
        type        = "AWS"
        identifiers = var.operator_role_arns
      }

      actions   = ["s3:ListBucket"]
      resources = [aws_s3_bucket.tenant_sandbox[0].arn]
    }
  }

  dynamic "statement" {
    for_each = var.enable_operator_cp_access ? ["create"] : []
    content {
      sid    = "AllowOperatorObjectAccess"
      effect = "Allow"

      principals {
        type        = "AWS"
        identifiers = var.operator_role_arns
      }

      actions = [
        "s3:GetObject",
        "s3:PutObject",
        "s3:DeleteObject",
      ]
      resources = ["${aws_s3_bucket.tenant_sandbox[0].arn}/*"]
    }
  }
}

resource "aws_s3_bucket_policy" "tenant_sandbox" {
  count = local.create_sandbox_bucket ? 1 : 0

  bucket = aws_s3_bucket.tenant_sandbox[0].id
  policy = data.aws_iam_policy_document.tenant_sandbox[0].json
}
