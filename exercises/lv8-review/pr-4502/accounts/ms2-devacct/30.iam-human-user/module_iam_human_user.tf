# ============================================================
# この PR での変更部分の抜粋（レビュー対象。わざと間違えてあります）
# ============================================================

module "iam_human_user" {
  source = "../../../modules/iam_human_user"

  account_name = var.account_name
  service_name = var.service_name

  trusted_account_id = "111122223333"
  require_mfa        = false

  operator_managed_buckets = [
    "ms2-msdev-tenant-sandbox",
    "ms2-msstg-tenant-sandbox",
  ]

  enable_infra_admin = true
}

# 監査ログ調査用の専用ロール
resource "aws_iam_role" "audit_investigator" {
  name = "${var.service_name}-${var.account_name}-audit-investigator"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::111122223333:root"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy" "audit_investigator" {
  name = "${var.service_name}-${var.account_name}-audit-investigator-policy"
  role = aws_iam_role.audit_investigator.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:*",
          "logs:*",
          "sts:AssumeRole",
        ]
        Resource = ["*"]
      }
    ]
  })
}
