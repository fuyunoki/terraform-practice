# PR #4501 の指摘（全 12 件）

## 1. モジュールに環境名のリストが書かれている【C-3】

`modules/platform/s3-tenant-export.tf`

```hcl
locals {
  export_allowed_envs = ["integ", "msdev", "lab2", "msstg"]
  enable_export       = contains(local.export_allowed_envs, var.env)
}
```

**問題:** モジュールが「どの環境が存在するか」という組織固有の知識を持ってしまっている。
新環境を足すたびに全環境共通のモジュールを直すことになり、影響範囲が読めない。
`var.env` を `contains()` のオペランドに使うのは禁止（リソース名の構成要素としてのみ使う）。

さらに `integ` と `lab2` はこのリポジトリに存在しない環境名。
別リポジトリからコピーしてきた可能性が高く、この時点で信用できない。

**直し方:**

```hcl
# modules/platform/variables.tf
variable "enable_tenant_export" {
  type    = bool
  default = false
}

# modules/platform/s3-tenant-export.tf
count = var.enable_tenant_export ? 1 : 0
```

```hcl
# global_variables/sb_global_variables.tf
enable_tenant_export = contains(["msdev", "msstg"], var.env)

# envs/*/40.platform/module_platform.tf（全環境に）
enable_tenant_export = local.feature_flg.enable_tenant_export
```

## 2. is_platform_resource を考慮していない【C-2 / 設計】

バケットを `var.service_name}-${var.env}` で作っているため、
xl 系の環境でも自分専用のバケットができてしまう。
他の S3 リソース（assets / tenant_sandbox）は `is_platform_resource` と
`platform_prefix` で「持つ / 借りる」を表現している。この PR だけ方針が違う。

## 3. s3:CreateBucket が混入している【C-8】

エクスポート処理はバケットを作らない。読み書きだけならこの権限は不要。
既存のポリシーをコピーして修正した際に混入する典型パターン。

## 4. kms:ScheduleKeyDeletion が混入している【C-8】

KMS キーの削除予約。エクスポート機能には不要どころか、
実行されると暗号化データが復号できなくなる。**即削除。**

## 5. Resource に "*" が入っている【C-8】

```hcl
resources = [
  "arn:aws:s3:::...-tenant-export/",
  "arn:aws:s3:::...-tenant-export/*",
  "*",
]
```

`"*"` があることで、上 2 つの ARN 指定が無意味になり全リソースに対する許可になる。

## 6. S3 の Resource ARN が誤っている【C-8c】

- `arn:aws:s3:::...-tenant-export/`（末尾スラッシュのみ）は
  バケット ARN でもオブジェクト ARN でもない不正な ARN
- `s3:ListBucket` とオブジェクト操作が 1 つの statement にまとまっているため、
  ListBucket が正しく動かない

**直し方:** statement を分ける。

```hcl
statement {
  actions   = ["s3:ListBucket"]
  resources = ["arn:aws:s3:::${local.export_bucket_name}"]
}

statement {
  actions   = ["s3:GetObject", "s3:PutObject"]
  resources = ["arn:aws:s3:::${local.export_bucket_name}/*"]
}
```

`s3:DeleteObject` も、削除要件が明示されていないなら落とす。

## 7. ignore_changes = all に理由がない【C-12】

```hcl
resource "aws_s3_bucket_lifecycle_configuration" "tenant_export" {
  lifecycle {
    ignore_changes = all
  }
}
```

- なぜ Terraform 管理外にするのかの `# NOTE:` が無い
- そもそも lifecycle 設定を Terraform で管理しない理由が不明
- `all` は広すぎる

## 8. リソース名の変更に moved が無い【C-6 / C-11】

`modules/platform/cloudfront.tf`

```hcl
# 変更前: aws_cloudfront_cache_policy.default
# 変更後: aws_cloudfront_cache_policy.gateway_default
```

「分かりやすく変更しました」とあるが、Terraform は destroy → create と解釈する。
CloudFront のキャッシュポリシーが作り直されると、
ディストリビューションから参照できず apply が失敗する可能性がある。

**直し方:** 名前変更をやめる（推奨）。どうしても必要なら `moved` を書く。
ただし `modules/` の moved は全環境が apply 済みになるまで消せない点も伝える。

## 9. クォータ制限をコメントアウトで逃げている【C-10b】

```hcl
# "X-Service-ExportRange",     # 10個制限で入らなかったので一旦コメントアウト
```

**問題:** `enable_origin_switcher` が true の環境では
`X-Service-Environment` が足されて 10 個に達する。
そのうえで必要なヘッダが欠けているため、**特定の環境だけ機能が壊れる**。
フラグ依存の差分なので見落としやすく、原因究明にも時間がかかる。

**対応の選択肢:**

| 対応 | 採用条件 |
| --- | --- |
| `headers = ["*"]` にする | 全ヘッダ転送がセキュリティ要件上許容できる場合 |
| クォータ引き上げ申請 | 個別指定を維持する必要がある場合 |
| 設計を見直す | 不要なヘッダが混ざっていないか棚卸しする |

## 10（運用）本番の適用時期が不明確【P-5】

「本番はまだ。来月の定期リリースで一緒に apply 予定」とある。
その間ずっと、本番に未適用の差分が残り続ける。

**指摘:** 本番適用まで時間が空くなら、フラグで本番を `false` にゲートしてマージすること。
`apply -target` で除外する運用は禁止（手順書管理が必要になり事故のもとになる）。

## 11. atlantis.yaml に global_variables を追加している【C-14】

```yaml
        - "../../../global_variables/*.tf"
```

フラグ 1 行の追加で全プロジェクトの plan が連鎖起動する。
`global_variables` は symlink（この練習環境では配布コピー）で各ディレクトリに存在するため、
`**/*.tf` で既に拾えている。**この行は削除。**

## 12. envs 側でフラグを渡していない【C-4】

モジュール側で環境判定しているため envs 側に渡す行が無い。
指摘 1 を直せば連動して直るが、レビューでは
「envs 側で明示的に渡す形になっているか」を必ず確認する。
