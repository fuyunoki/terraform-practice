# PR #4501 テナント別エクスポート機能の追加

## 概要

テナントごとのデータをエクスポートする機能を追加します。
エクスポート用の S3 バケットと、そこへアクセスするための IAM 権限を追加しました。

また、エクスポート機能で使うヘッダを CloudFront で転送する必要があったため、
キャッシュポリシーのヘッダ設定も変更しています。

## 影響環境

全環境（本番含む）

## plan

msdev のみ実施済み。本番はまだ。来月の定期リリースで一緒に apply 予定です。

## 変更ファイル

- modules/platform/s3-tenant-export.tf（新規）
- modules/platform/cloudfront.tf（変更）
- envs/msdev/40.platform/module_platform.tf（変更）
- atlantis.yaml（変更）
