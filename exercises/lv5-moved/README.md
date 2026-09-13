# Lv5: moved ブロック（destroy を出さないリファクタ）

## 前提

Terraform は「リソースのアドレス」で state と現実を紐づけています。

```
aws_s3_bucket.assets        ← アドレス
aws_s3_bucket.assets[0]     ← count を足すと別アドレスになる
aws_s3_bucket.static_assets ← 名前を変えると別アドレスになる
```

アドレスが変わると、Terraform は**別物になった = 消して作り直す**と解釈します。
S3 や RDS でこれをやると事故になります。

## 課題 1

`modules/ops/kms.tf` の `aws_cloudwatch_log_group.app` を、
「フラグで作る / 作らない」を切り替えられるようにしたい。

```hcl
resource "aws_cloudwatch_log_group" "app" {
  count = var.enable_app_log_group ? 1 : 0
  ...
}
```

このまま PR を出すと plan に何が出ますか。
それを防ぐために何を書きますか。**実際にコードを書いてください。**

## 課題 2

`modules/platform/alb.tf` の `aws_lb_target_group.backend_blue` という名前を
`aws_lb_target_group.backend_primary` に変えたい、という PR が来ました。
レビュアーとして何と言いますか。

## 課題 3

`modules/db_cluster/moved.tf` に書かれている moved ブロックを読んでください。

```hcl
moved {
  from = aws_rds_cluster_parameter_group.main
  to   = aws_rds_cluster_parameter_group.main[0]
}
```

1. この moved はいつ削除できますか
2. `envs/msdev/` の中に書かれた moved だったら、削除条件はどう変わりますか
3. まだ削除できないとき、どう書き残しておきますか

## 課題 4

moved を書いたのに plan に destroy が出ました。考えられる原因を 2 つ挙げてください。
