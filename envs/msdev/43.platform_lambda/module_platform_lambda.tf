module "platform_lambda" {
  source = "../../../modules/platform_lambda"

  env          = var.env
  service_name = var.service_name

  kms_key_arn           = data.terraform_remote_state.ops.outputs.kms_key_arn
  log_retention_in_days = 14

  # NOTE: バッチの読み書き先は platform_env 側のバケット。
  #       remote_state を増やさないよう、バケット名は命名規則から組み立てる。
  target_bucket_name = "${local.platform_prefix}-assets"

  enable_batch     = local.enable_flg.enable_batch
  enable_debug_log = local.development_mode_flg.enable_debug_log
}
