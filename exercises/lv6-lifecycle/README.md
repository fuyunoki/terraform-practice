# Lv6: lifecycle（Terraform 管理範囲の線引き）

## 課題 1: 読む

次の 3 つのコードを開いて、それぞれ「なぜそう書いてあるか」を説明してください。

1. `modules/platform/ecs.tf` の `aws_ecs_task_definition.backend` → `ignore_changes = all`
2. `modules/platform/ecs.tf` の `aws_ecs_service.backend` → `ignore_changes = [...]` の 4 項目
3. `modules/db_cluster/rds.tf` の `aws_rds_cluster.main` → `prevent_destroy = true`

## 課題 2: 判断する

次の変更依頼それぞれについて、Terraform で対応できるか・どう書くかを答えてください。

| # | 依頼 | |
| --- | --- | --- |
| A | msdev の ECS タスク数を 1 → 3 に増やしたい | |
| B | msprod の ECS コンテナに環境変数 `FEATURE_X=true` を足したい | |
| C | msdev の Aurora を一度消して作り直したい | |
| D | SSM パラメータ `EXTERNAL_API/API_KEY` の値を新しいキーに変えたい | |
| E | msdev の ECS でコンテナに入って調査したい | |

## 課題 3: 書く

`modules/platform/cloudfront.tf` の `aws_cloudfront_distribution.main` に対して、
「エイリアス（独自ドメイン）は別チームが AWS コンソールから設定するので
Terraform では管理しない」ことになりました。

どう書きますか。書き方だけでなく、**レビューで求められるもの**も答えてください。

## 課題 4: 危険を見抜く

次の PR が来ました。指摘すべき点は何ですか。

```hcl
resource "aws_s3_bucket" "assets" {
  count = var.is_platform_resource ? 1 : 0

  bucket = "${local.platform_prefix}-assets"

  lifecycle {
    ignore_changes = all
  }
}
```
