module "account_management" {
  source = "../../../modules/account_management"

  account_name = var.account_name
  service_name = var.service_name

  notification_email = var.notification_email
  monthly_budget_usd = 2000

  # 開発アカウントはコスト変動が大きいのでしきい値を緩くする
  budget_threshold_percent = local.account_feature_flg.enable_relaxed_budget ? 95 : 80

  enable_guardduty_export = local.account_feature_flg.enable_guardduty_export
  enable_securityhub      = local.account_feature_flg.enable_securityhub
  enable_backup_vault     = local.account_feature_flg.enable_backup_vault
}
