# ============================================================
# この PR で追加されたファイル（レビュー対象。わざと間違えてあります）
# ============================================================

locals {
  # エクスポート機能を有効にする環境
  export_allowed_envs = [
    "integ",
    "msdev",
    "lab2",
    "msstg",
  ]

  enable_export = contains(local.export_allowed_envs, var.env)
}

resource "aws_s3_bucket" "tenant_export" {
  count = local.enable_export ? 1 : 0

  bucket = "${var.service_name}-${var.env}-tenant-export"
}

data "aws_iam_policy_document" "tenant_export" {
  count = local.enable_export ? 1 : 0

  statement {
    sid    = "AllowExportJob"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = var.operator_role_arns
    }

    actions = [
      "s3:ListBucket",
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:CreateBucket",
      "kms:Decrypt",
      "kms:GenerateDataKey",
      "kms:ScheduleKeyDeletion",
    ]

    resources = [
      "arn:aws:s3:::${var.service_name}-${var.env}-tenant-export/",
      "arn:aws:s3:::${var.service_name}-${var.env}-tenant-export/*",
      "*",
    ]
  }
}

resource "aws_s3_bucket_policy" "tenant_export" {
  count = local.enable_export ? 1 : 0

  bucket = aws_s3_bucket.tenant_export[0].id
  policy = data.aws_iam_policy_document.tenant_export[0].json
}

resource "aws_s3_bucket_lifecycle_configuration" "tenant_export" {
  count = local.enable_export ? 1 : 0

  bucket = aws_s3_bucket.tenant_export[0].id

  rule {
    id     = "expire"
    status = "Enabled"

    filter {}

    expiration {
      days = 7
    }
  }

  lifecycle {
    ignore_changes = all
  }
}
