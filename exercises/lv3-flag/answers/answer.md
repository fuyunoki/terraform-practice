# Lv3 解答

## 1. global_variables/sb_global_variables.tf

`feature_flg` に 1 行足す。

```hcl
  feature_flg = {
    ...
    # CloudFront アクセスログ。まず開発系のみ。本番展開は別 PR で行う。
    enable_cloudfront_access_log = contains(["msdev", "msstg"], var.env)
  }
```

## 2. modules/platform/variables.tf

```hcl
variable "enable_cloudfront_access_log" {
  type        = bool
  default     = false
  description = "CloudFront のアクセスログを logs バケットに出すか"
}
```

`default = false`（無効側）にするのがルール。
明示的に有効化しない限り動かない設計にすることで、意図しない環境への影響を防ぐ。

## 3. modules/platform/cloudfront.tf

```hcl
locals {
  # NOTE: logs バケットは実体を持つ環境にしかない。
  #       借りる側（xl 系）でフラグが true でも出力先が無いので無効にする。
  enable_cloudfront_access_log = var.enable_cloudfront_access_log && var.is_platform_resource
}

resource "aws_cloudfront_distribution" "main" {
  ...

  dynamic "logging_config" {
    for_each = local.enable_cloudfront_access_log ? ["create"] : []
    content {
      bucket          = aws_s3_bucket.logs[0].bucket_domain_name
      prefix          = "cloudfront/"
      include_cookies = false
    }
  }
}
```

ポイント:

- モジュール内で `var.env` を見ていない（環境判定は envs 側）
- `is_platform_resource` との AND を**モジュール側で**取っている。
  これは環境固有の知識ではなく「出力先リソースが存在するか」という
  モジュール内部の整合性の話なので、モジュールに書いてよい
- `aws_s3_bucket.logs[0]` の `[0]` を忘れない（count 付きリソース）

## 4. envs/*/40.platform/module_platform.tf

全 9 環境に 1 行ずつ足す。

```hcl
  enable_cloudfront_access_log = local.feature_flg.enable_cloudfront_access_log
```

**全環境に足すのが正解。**「msdev と msstg だけに書けばいい」は不正解。
フラグ側で false になるので渡す行自体は全環境に書き、
「どこで有効か」は `global_variables` の 1 箇所を見れば分かる状態にする。

## 5. 同期

```bash
bash tools/sync-shared.sh
bash tools/sync-shared.sh --check
```

`global_variables` を直したので必須。忘れると配布先が古いままになる。

## 確認の問いの答え

**xldev で true にしたら:**
`aws_s3_bucket.logs` が xldev の state に存在しない（count = 0）ため、
`aws_s3_bucket.logs[0]` の参照でエラーになる。
だから解答では `is_platform_resource` との AND を取っている。

**atlantis.yaml を触る必要があるか:**
不要。`global_variables` は各ディレクトリに配布（実務では symlink）されているので
`**/*.tf` で既に拾われる。
むしろ `when_modified` に `global_variables` のパスを足すのは禁止（全環境の plan が連鎖する）。

**全環境 true になったら:**
フラグを削除して、`logging_config` を無条件のブロックに書き換える。
制御していないフラグを残すと「どこかで false かもしれない」と読む人に思わせる分、有害。
