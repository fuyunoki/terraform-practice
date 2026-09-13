# Lv4: リソースを足す

## 課題

バッチ処理が失敗したデータを退避する S3 バケット `retry-queue` を追加したい。

要件:

- バケット名は命名規則に従う（実体を持つ環境の名前を使う）
- 実体を持つ環境（`is_platform_resource = true`）にだけ作る
- 暗号化と public access block は他のバケットと同じ方針にそろえる
- バッチ Lambda（`modules/platform_lambda`）から読み書きできるようにする
  - 一覧取得・取得・保存はするが、**削除はしない**
- オブジェクトは 30 日で自動削除する。ただし本番・準本番では削除しない
- 追加したバケット名を SSM パラメータに出す（アプリが参照するため）

## 作るファイル

- `modules/platform/s3-retry-queue.tf`（新規）
- `modules/platform/variables.tf`（追記）
- `modules/platform/outputs.tf`（追記）
- `modules/platform_lambda/lambda.tf`（IAM ポリシー追記）
- `envs/*/40.platform/module_platform.tf`（フラグを渡す）
- `global_variables/sb_global_variables.tf`（必要なら）

## 落とし穴（ここを間違えると指摘されます）

- `s3:ListBucket` と `s3:GetObject` の Resource ARN は形が違う
- 30 日 TTL の「本番では削除しない」を、モジュール内で環境名判定して実装しないこと
- 既存の `enable_ttl` フラグが使えないか先に確認すること

## 確認の問い

- このバケットを xldev から使う場合、バケット名はどうなりますか
- SSM パラメータは `envs/` と `modules/` のどちらに書くべきですか。理由は
