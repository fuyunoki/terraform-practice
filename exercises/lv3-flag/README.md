# Lv3: フラグを足す

## 課題

CloudFront のアクセスログを S3 に出す機能を追加したい。
ただし **まずは msdev と msstg だけ**で有効にし、本番（msprod / xlprod1 / sbprod）と
準本番（demo）には後日展開する。

次を実装してください。

1. `global_variables/sb_global_variables.tf` に `enable_cloudfront_access_log` フラグを足す
   （msdev / msstg のみ true）
2. `modules/platform/variables.tf` に variable を足す（default は無効）
3. `modules/platform/cloudfront.tf` の `aws_cloudfront_distribution` に
   `logging_config` ブロックを**条件付きで**足す
   - 出力先は `modules/platform/s3-assets.tf` の `aws_s3_bucket.logs`
   - prefix は `cloudfront/`
4. 全環境の `envs/*/40.platform/module_platform.tf` でフラグを渡す
5. 配布ファイルを同期する

## 制約（守らないと不正解）

- `modules/` の中に環境名（`"msdev"` など）を書かないこと
- `logs` バケットは `is_platform_resource` の環境にしか存在しない。
  借りる側（xldev など）で有効にすると壊れる。その考慮を入れること
- variable の default は無効側にすること

## 確認の問い

- xldev でこのフラグを true にしたら何が起きますか
- このフラグを足したあと、`atlantis.yaml` は触る必要がありますか
- 将来 5 環境すべてで true になったら、このフラグはどうしますか

## ヒント

条件付きでブロックを足すときは `dynamic` を使います。

```hcl
dynamic "logging_config" {
  for_each = <条件> ? ["create"] : []
  content {
    bucket = ...
    prefix = ...
  }
}
```
