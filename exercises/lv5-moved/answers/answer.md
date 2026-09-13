# Lv5 解答

## 課題 1

**plan に出るもの:**

```
# module.ops.aws_cloudwatch_log_group.app will be destroyed
- resource "aws_cloudwatch_log_group" "app" { ... }

# module.ops.aws_cloudwatch_log_group.app[0] will be created
+ resource "aws_cloudwatch_log_group" "app" { ... }
```

アドレスが `app` → `app[0]` に変わるため destroy → create になる。
ロググループが作り直されると**過去のログが消える**。

**書くコード:**

```hcl
# modules/ops/moved.tf
# TODO: 後に削除（このモジュールを参照する全環境が apply 済みになったら）
moved {
  from = aws_cloudwatch_log_group.app
  to   = aws_cloudwatch_log_group.app[0]
}
```

これで state 上のアドレスだけが付け替えられ、plan は no-op になる。

## 課題 2

**「リソース名を変えないでください」と言う。**

理由:

- Terraform はリソース名の変更を destroy → create と解釈する
- ALB のターゲットグループが作り直されると、CodeDeploy の設定と食い違い
  デプロイが失敗する可能性がある
- そもそも名前を変える実利がない（読みやすさのためだけなら見送る）

どうしても変えたい場合は `moved` をセットで求める。

```hcl
moved {
  from = aws_lb_target_group.backend_blue
  to   = aws_lb_target_group.backend_primary
}
```

ただし `modules/` の変更は全環境に効くため、**全環境が apply 済みになるまで
moved を消せない**という運用コストが発生する。
それを踏まえて「本当に今やるべきか」を確認するのがレビュアーの仕事。

## 課題 3

1. **このモジュール（`modules/db_cluster`）を参照する全環境が apply 済みになったら。**
   参照環境は `grep -rln "modules/db_cluster" envs` で確認できる
   （msdev / msstg / msprod / sbprod の 41.db_clusters）。
   本番の apply が後回しになっている間は消せない。

2. `envs/<env>/` に書かれた moved なら、**その環境が apply 済みなら削除できる。**
   影響範囲が 1 state に閉じているため。

3. `// TODO: 後に削除` のコメントを付けて残す。
   実際に `modules/db_cluster/moved.tf` がその形になっている。
   コメントが無いと「これは何のために残っているのか」が分からず永久に残る。

## 課題 4

**原因 1: `from` のアドレスが実際の state と違う**

モジュール内に書いた moved の `from` は、モジュール内の相対アドレス
（`aws_rds_cluster_parameter_group.main`）で書く。
`module.db_cluster.aws_rds_cluster_parameter_group.main` のように
モジュールパスを付けると一致しない。

**原因 2: destroy の理由が moved と無関係**

アドレス変更ではなく、「変更できない属性（ForceNew）を変えた」ために
作り直しになっているケース。例:

- S3 バケットの `bucket`（名前）を変えた
- RDS の `cluster_identifier` を変えた
- サブネットの `cidr_block` を変えた

この場合 moved では解決しない。plan の出力に
`# forces replacement` と書かれた属性があるかを確認する。

**補足:** `from` に対応する `resource` ブロックがコード上に残っていると Terraform はエラーになる。
リネーム済みなら自然に満たされるが、書き間違いの検知に使える。
