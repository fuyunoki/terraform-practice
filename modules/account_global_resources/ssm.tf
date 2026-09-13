# =============================================================================
# SSM パラメータ（機密値）
#
# パスワードや API キーを .tf に書くわけにはいかないので、
# Terraform は「箱」だけ作り、中身は apply 後に手動（またはコンソール）で入れる。
#
# value が "__dummy_value__" のままのパラメータ = まだ未設定、という運用。
# =============================================================================

locals {
  secure_parameters = {
    "EXTERNAL_API/API_KEY"     = "外部 API のアクセスキー"
    "EXTERNAL_API/API_SECRET"  = "外部 API のシークレット"
    "MAIL/SMTP_PASSWORD"       = "SMTP 送信パスワード"
  }
}

resource "aws_ssm_parameter" "secure" {
  for_each = local.secure_parameters

  name        = "${var.ssm_parameter_prefix}/${each.key}"
  description = each.value
  type        = "SecureString"
  value       = "__dummy_value__"

  # NOTE: 実値は Terraform の管理外（手動投入）。ここを外すと apply のたびに
  #       ダミー値で上書きされて本番が壊れる。
  lifecycle {
    ignore_changes = [value]
  }
}
