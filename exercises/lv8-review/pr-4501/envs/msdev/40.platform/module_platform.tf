# ============================================================
# この PR での変更部分の抜粋（レビュー対象。わざと間違えてあります）
# ============================================================

module "platform" {
  source = "../../../modules/platform"

  # ...（既存の引数は省略）...

  enable_sandbox_bucket     = local.feature_flg.enable_sandbox_bucket
  enable_operator_cp_access = local.feature_flg.enable_operator_cp_access
  enable_ttl                = local.feature_flg.enable_ttl

  # エクスポート機能はモジュール側の locals で環境を判定しているので
  # ここでは何も渡していません
}
