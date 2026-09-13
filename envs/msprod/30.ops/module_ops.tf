module "ops" {
  source = "../../../modules/ops"

  env          = var.env
  service_name = var.service_name

  # NOTE: 本番は誤削除からの復旧猶予を長めに取る
  kms_deletion_window_in_days = 30
  log_retention_in_days       = 90

  enable_waf               = true
  waf_allowed_ip_addresses = []
}
