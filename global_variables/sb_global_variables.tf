# =============================================================================
# 全環境共通のフラグ定義
#
# 実リポジトリではこのファイルは symlink で全 state ディレクトリから参照される。
# この練習リポジトリでは Windows の都合で「実体コピー」を配布している。
#   正: global_variables/sb_global_variables.tf  ← ここだけを編集する
#   副: envs/<env>/<NN.dir>/sb_global_variables.tf ← tools/sync-shared.sh で同期される
#
# 注意: このファイルを直すと全環境の plan に影響する。
#       atlantis.yaml の when_modified に global_variables を足してはいけない。
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # feature_flg: 機能の段階的リリース制御。
  #   「まず開発環境だけ true にして、本番は後から」を表現する場所。
  # ---------------------------------------------------------------------------
  feature_flg = {
    # テナント検証用の S3 バケット。開発系だけに置く。
    enable_sandbox_bucket = contains(["msdev", "xldev", "uatdev", "msstg"], var.env)

    # sandbox バケットへ operator ロールからのアクセスを許可するか。
    enable_operator_cp_access = contains(["msdev", "msstg"], var.env)

    # オブジェクトの TTL（自動削除）。本番・準本番では消えては困るので無効。
    enable_ttl = !contains(["msprod", "xlprod1", "sbprod", "demo"], var.env)

    # CloudFront のオリジン切り替え（新基盤への移行検証中）。
    enable_origin_switcher = contains(["msdev", "msstg"], var.env)

    # 監査ログの長期保管（本番系のみ）。
    enable_audit_log_archive = contains(["msprod", "xlprod1", "sbprod"], var.env)
  }

  # ---------------------------------------------------------------------------
  # enable_flg: サービス単位の有効・無効。
  #   「この環境ではこの機能そのものを使わない」を表現する場所。
  # ---------------------------------------------------------------------------
  enable_flg = {
    enable_ecsite   = contains(["msdev", "msstg", "msprod", "sbprod"], var.env)
    enable_querydb  = contains(["msdev", "msstg", "msprod"], var.env)
    enable_batch    = !contains(["xldev", "xlstg1", "xlprod1", "uatdev"], var.env)
  }

  # ---------------------------------------------------------------------------
  # development_mode_flg: 開発環境専用機能。本番で true にしてはいけないもの。
  # ---------------------------------------------------------------------------
  development_mode_flg = {
    # ECS Exec（コンテナに入れる）。本番では常に false。
    enable_ecs_exec = contains(["msdev", "xldev", "uatdev", "msstg", "xlstg1"], var.env)

    # RDS の削除保護を外す（開発環境を作り直せるようにするため）。
    disable_deletion_protection = contains(["msdev", "xldev", "uatdev"], var.env)

    # デバッグ用のログレベル。
    enable_debug_log = contains(["msdev", "xldev"], var.env)
  }

  # ---------------------------------------------------------------------------
  # querydb_feature_flg: QueryDB 固有のフラグ。
  # ---------------------------------------------------------------------------
  querydb_feature_flg = {
    enable_reader_instance = contains(["msprod", "sbprod"], var.env)
    enable_slow_query_log  = !contains(["msprod", "xlprod1", "sbprod"], var.env)
  }
}
