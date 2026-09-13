# 環境ごとに値が変わる設定値は SSM で持つ（アプリ起動時に読む想定）。
resource "aws_ssm_parameter" "app_endpoint" {
  name  = "${var.parameter_store_prefix}/APP/ENDPOINT"
  type  = "String"
  value = "https://${aws_cloudfront_distribution.main.domain_name}"
}

resource "aws_ssm_parameter" "sandbox_bucket" {
  count = var.enable_sandbox_bucket ? 1 : 0

  name  = "${var.parameter_store_prefix}/APP/SANDBOX_BUCKET"
  type  = "String"
  value = local.sandbox_bucket_name
}

# NOTE: 機密値は箱だけ作って、中身は apply 後に手動で入れる。
#       "__dummy_value__" のままなら未設定という意味。
resource "aws_ssm_parameter" "app_secret_key" {
  name  = "${var.parameter_store_prefix}/APP/SECRET_KEY"
  type  = "SecureString"
  value = "__dummy_value__"

  lifecycle {
    ignore_changes = [value]
  }
}
