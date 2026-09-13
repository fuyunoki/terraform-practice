# =============================================================================
# 人が使う IAM ロール
#
# ロールを新規に足す前に、まず operator / infra-admin で賄えないかを検討すること。
#   operator    : 恒常的な運用手順として定着している操作
#   infra-admin : 一時的・例外的な操作（踏み台経由）
# =============================================================================

module "iam_human_user" {
  source = "../../../modules/iam_human_user"

  account_name = var.account_name
  service_name = var.service_name

  # 踏み台アカウント（ここからしか Assume できない）
  trusted_account_id = "111122223333"
  require_mfa        = true

  # NOTE: operator が触ってよいバケットだけを明示する。
  #       ListBucket と GetObject/PutObject で ARN の形が違う点はモジュール側で吸収している。
  operator_managed_buckets = ["ms2-msdev-tenant-sandbox", "ms2-msstg-tenant-sandbox"]

  enable_infra_admin = true
}
