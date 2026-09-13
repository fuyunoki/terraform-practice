resource "aws_backup_vault" "main" {
  count = var.enable_backup_vault ? 1 : 0

  name = "${local.name_prefix}-backup-vault"
}

resource "aws_backup_plan" "main" {
  count = var.enable_backup_vault ? 1 : 0

  name = "${local.name_prefix}-backup-plan"

  rule {
    rule_name         = "daily"
    target_vault_name = aws_backup_vault.main[0].name
    schedule          = "cron(0 17 * * ? *)"

    # NOTE: ここの lifecycle は Terraform のメタ引数ではなく AWS Backup の設定ブロック。
    #       ignore_changes などを書く lifecycle とは別物なので混同しないこと。
    lifecycle {
      delete_after = var.backup_retention_days
    }
  }
}
