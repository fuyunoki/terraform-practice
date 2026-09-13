# ============================================================
# この PR での変更部分の抜粋（レビュー対象。わざと間違えてあります）
# ============================================================

locals {
  feature_flg = {
    enable_sandbox_bucket = contains(["msdev", "xldev", "uatdev", "msstg"], var.env)

    # 全環境で有効になったので true にしました
    enable_secretlog = true

    # 監査ログ調査機能
    enable_audit_investigation = contains(["msdev", "msstg", "msprod", "xlprod1", "sbprod", "demo", "xldev", "uatdev", "xlstg1"], var.env)
  }
}
