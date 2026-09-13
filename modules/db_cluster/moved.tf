# =============================================================================
# moved ブロック
#
# もともと count なしで書かれていた parameter group に count を足したとき、
# アドレスが aws_rds_cluster_parameter_group.main -> .main[0] に変わる。
# Terraform はこれを「削除して作り直し」と解釈するため、moved で state 上の
# アドレスだけを付け替えている。
#
# TODO: 後に削除
#   modules/ に置いた moved は、このモジュールを参照する全環境が apply 済みに
#   なるまで消せない。本番環境の apply が後回しになっている間は残しておく。
# =============================================================================

moved {
  from = aws_rds_cluster_parameter_group.main
  to   = aws_rds_cluster_parameter_group.main[0]
}
