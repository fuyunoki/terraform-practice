# Terraform 超入門

## 何をするツールか

AWS の設定を画面でポチポチ作る代わりに、`.tf` ファイルに書いて管理します。
コードが「正」で、画面での手作業は原則しません。

## 3 つの登場人物

```
.tf ファイル … こうあってほしい状態（人が書く）
tfstate      … Terraform が把握している今の状態（自動で作られる）
AWS          … 本当の今の状態
```

- `terraform plan` … `.tf` と tfstate を比べて「これから何が起きるか」を出す
- `terraform apply` … plan の内容を AWS に反映し、tfstate を更新する

**plan を読めることが仕事の 8 割です。** 記号の意味だけ覚えてください。

| 記号 | 意味 | 危険度 |
| --- | --- | --- |
| `+` | 作成 | 低（でも意図した作成か確認） |
| `~` | 変更（そのまま更新） | 中 |
| `-/+` | 作り直し（destroy → create） | **高** |
| `-` | 削除 | **高** |

DB や S3 に `-` や `-/+` が出ていたら、apply する前に必ず止まって理由を確認します。

## state はどこにあるか

`backend.tf` に書いてあります。S3 に置き、DynamoDB で「同時に触らないためのロック」を取ります。

```hcl
terraform {
  backend "s3" {
    bucket         = "ms2-devacct-terraform-tfstate"
    key            = "msdev/40.platform/terraform.tfstate"
    dynamodb_table = "ms2-devacct-terraform-lock"
  }
}
```

このリポジトリでは **1 ディレクトリ = 1 state** です。
`envs/msdev/40.platform` と `envs/msdev/41.db_clusters` は別々の state を持ちます。

## 文法（これだけ知っていれば読める）

```hcl
# リソースを 1 つ作る
resource "aws_s3_bucket" "example" {
  bucket = "my-bucket"
}

# 外から受け取る値
variable "env" {
  type    = string
  default = "msdev"
}

# ファイル内で使い回す計算結果
locals {
  bucket_name = "${var.service_name}-${var.env}-data"
}

# 既存の情報を読む（作らない）
data "aws_caller_identity" "current" {}

# 他の state に公開する値
output "bucket_arn" {
  value = aws_s3_bucket.example.arn
}

# 別のディレクトリのコード（モジュール）を呼ぶ
module "platform" {
  source = "../../../modules/platform"
  env    = var.env
}
```

参照の書き方:

| 書き方 | 意味 |
| --- | --- |
| `var.env` | variable の値 |
| `local.name_prefix` | locals の値 |
| `aws_s3_bucket.example.arn` | 同じ state 内の他リソースの属性 |
| `module.platform.alb_dns_name` | 呼んだモジュールの output |
| `data.terraform_remote_state.network.outputs.vpc` | **別の state** の output |

## 作る / 作らないの切り替え

```hcl
# リソースまるごとの ON/OFF は count
resource "aws_s3_bucket" "example" {
  count  = var.enable_feature ? 1 : 0
  bucket = "my-bucket"
}
# count が付くと参照は example[0].arn になる（ここが後で効いてくる）

# リソースの中のブロックだけ足したい場合は dynamic
dynamic "statement" {
  for_each = var.enable_operator_cp_access ? ["create"] : []
  content {
    # ...
  }
}

# 同じ形のリソースを複数作るのは for_each
resource "aws_subnet" "private" {
  for_each          = local.private_subnets
  cidr_block        = each.value.cidr
  availability_zone = each.value.az
}
```

## 覚えておくべき落とし穴

| やること | 起きること |
| --- | --- |
| リソース名（`"example"` の部分）を変える | destroy → create になる。`moved` ブロックで回避する |
| `count` を後から足す | アドレスが `example` → `example[0]` に変わる。これも `moved` が要る |
| `output` を消す・改名する | それを参照している別 state の plan が壊れる |
| `lifecycle { prevent_destroy = true }` のリソースを消そうとする | apply がエラーで止まる（意図した安全装置） |
