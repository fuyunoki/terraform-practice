# Lv4 解答

## modules/platform/variables.tf（追記）

```hcl
variable "enable_retry_queue_bucket" {
  type        = bool
  default     = false
  description = "バッチ失敗データの退避用バケットを作るか"
}

variable "retry_queue_ttl_days" {
  type    = number
  default = 30
}
```

`enable_ttl` は既存フラグ（`!contains(["msprod", "xlprod1", "sbprod", "demo"], var.env)`）で
「本番・準本番では自動削除しない」を既に表現している。**新しいフラグを作らずこれを使う。**

## modules/platform/s3-retry-queue.tf（新規）

```hcl
locals {
  create_retry_queue     = var.is_platform_resource && var.enable_retry_queue_bucket
  retry_queue_bucket_name = "${local.platform_prefix}-retry-queue"
}

resource "aws_s3_bucket" "retry_queue" {
  count = local.create_retry_queue ? 1 : 0

  bucket = local.retry_queue_bucket_name
}

resource "aws_s3_bucket_public_access_block" "retry_queue" {
  count = local.create_retry_queue ? 1 : 0

  bucket                  = aws_s3_bucket.retry_queue[0].id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "retry_queue" {
  count = local.create_retry_queue ? 1 : 0

  bucket = aws_s3_bucket.retry_queue[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.kms_key_arn
    }
  }
}

# NOTE: 消えて困る環境（本番・準本番）では envs 側から enable_ttl = false が渡る
resource "aws_s3_bucket_lifecycle_configuration" "retry_queue" {
  count = local.create_retry_queue && var.enable_ttl ? 1 : 0

  bucket = aws_s3_bucket.retry_queue[0].id

  rule {
    id     = "expire-retry-objects"
    status = "Enabled"

    filter {}

    expiration {
      days = var.retry_queue_ttl_days
    }
  }
}

resource "aws_ssm_parameter" "retry_queue_bucket" {
  count = local.create_retry_queue ? 1 : 0

  name  = "${var.parameter_store_prefix}/APP/RETRY_QUEUE_BUCKET"
  type  = "String"
  value = local.retry_queue_bucket_name
}
```

## modules/platform/outputs.tf（追記）

```hcl
output "retry_queue_bucket_name" {
  value = local.create_retry_queue ? aws_s3_bucket.retry_queue[0].bucket : null
}
```

## modules/platform_lambda/lambda.tf（IAM 追記）

```hcl
variable "retry_queue_bucket_name" {
  type    = string
  default = ""
}
```

```hcl
  # NOTE: ListBucket はバケット ARN（末尾 /* なし）
  dynamic "statement" {
    for_each = var.retry_queue_bucket_name != "" ? ["create"] : []
    content {
      sid       = "ListRetryQueue"
      effect    = "Allow"
      actions   = ["s3:ListBucket"]
      resources = ["arn:aws:s3:::${var.retry_queue_bucket_name}"]
    }
  }

  # NOTE: オブジェクト操作は /* 付き。削除要件が無いので DeleteObject は入れない。
  dynamic "statement" {
    for_each = var.retry_queue_bucket_name != "" ? ["create"] : []
    content {
      sid    = "ReadWriteRetryQueueObjects"
      effect = "Allow"
      actions = [
        "s3:GetObject",
        "s3:PutObject",
      ]
      resources = ["arn:aws:s3:::${var.retry_queue_bucket_name}/*"]
    }
  }
```

**よくある誤り:**

```hcl
# NG: ListBucket とオブジェクト操作を 1 つの statement にまとめ、
#     さらに末尾スラッシュだけの不正な ARN を書いている
Action   = ["s3:PutObject", "s3:GetObject", "s3:ListBucket"]
Resource = [
  "arn:aws:s3:::ms2-msdev-retry-queue/",    # ← バケットでもオブジェクトでもない
  "arn:aws:s3:::ms2-msdev-retry-queue/*",
]
```

これでは `ListBucket` が動かない。statement を分けるのが正解。

## global_variables/sb_global_variables.tf

```hcl
    # バッチ退避バケット。バッチが動く環境にだけ作る。
    enable_retry_queue_bucket = !contains(["xldev", "xlstg1", "xlprod1", "uatdev"], var.env)
```

## envs/*/40.platform/module_platform.tf

```hcl
  enable_retry_queue_bucket = local.feature_flg.enable_retry_queue_bucket
```

## envs/*/43.platform_lambda/module_platform_lambda.tf

```hcl
  retry_queue_bucket_name = "${local.platform_prefix}-retry-queue"
```

## 確認の問いの答え

**xldev から使う場合のバケット名:**
`ms2-msdev-retry-queue`。`local.platform_prefix`（= `service_name` + `platform_env`）で
組み立てているため、借りる側も同じ名前を指す。
`local.name_prefix`（自分の env）で組むと `ms2-xldev-retry-queue` となり、存在しないバケットを指してしまう。

**SSM パラメータをどちらに書くか:**
`modules/` 側。バケットを作るのと同じ場所で、同じ条件（`create_retry_queue`）で作る必要がある。
値は環境ごとに変わるが、それは `var.parameter_store_prefix` と
`local.platform_prefix` で表現されている。
「環境ごとに違う値だから envs に書く」ではなく「リソースと 1 対 1 で紐づくから同じ場所に書く」と考える。
