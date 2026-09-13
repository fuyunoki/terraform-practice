locals {
  name_prefix = "${var.service_name}-${var.env}"
}

# NOTE: KMS キーを消すと暗号化済みデータが復号できなくなる。
#       削除猶予期間を必ず置き、本番ではさらに長くする（envs/ 側から指定）。
resource "aws_kms_key" "main" {
  description             = "${local.name_prefix} common key"
  deletion_window_in_days = var.kms_deletion_window_in_days
  enable_key_rotation     = true
}

resource "aws_kms_alias" "main" {
  name          = "alias/${local.name_prefix}"
  target_key_id = aws_kms_key.main.key_id
}

resource "aws_cloudwatch_log_group" "app" {
  name              = "/${var.service_name}/${var.env}/app"
  retention_in_days = var.log_retention_in_days
  kms_key_id        = aws_kms_key.main.arn
}
