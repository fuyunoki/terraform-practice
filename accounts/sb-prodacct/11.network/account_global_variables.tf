# =============================================================================
# アカウント単位のフラグ定義
#
# envs/ 側は var.env で分岐するが、accounts/ 側には env が存在しないので
# var.account_name で分岐する。役割は sb_global_variables.tf と同じ。
# =============================================================================

locals {
  account_feature_flg = {
    # 本番アカウントだけ GuardDuty の検知結果を長期保管する
    enable_guardduty_export = contains(["ms2-prodacct", "sb-prodacct"], var.account_name)

    # SecurityHub は全アカウントで有効（※全アカウント true なので本来はフラグ不要。
    #   exercises/lv3 で「消す側」の題材として残してある）
    enable_securityhub = true

    # 開発アカウントだけ、コスト超過アラートのしきい値を緩くする
    enable_relaxed_budget = contains(["ms2-devacct"], var.account_name)

    # バックアップ Vault は本番アカウントのみ
    enable_backup_vault = contains(["ms2-prodacct", "sb-prodacct"], var.account_name)
  }
}
