# Lv1 解答

## 1. msdev の VPC

`accounts/ms2-devacct/11.network/module_network.tf`（実体は `modules/network/vpc.tf`）。

`envs/` に無いのは、1 つの AWS アカウントに複数環境（msdev / xldev / uatdev / msstg / xlstg1）が
同居しており、VPC は「アカウント側でまとめて管理する」方針だから。
環境ごとに作ると無駄が出るリソース（VPC / ECR / GuardDuty / 人の IAM）は `accounts/` に置く。

## 2. xldev と uatdev の VPC

- xldev: `accounts/ms2-devacct/11.network_xldev/`（専用の VPC がある）
- uatdev: `accounts/ms2-devacct/11.network/`（msdev と同じ VPC を共有している）

`envs/uatdev/40.platform/remote_state.tf` の key が `accounts/11.network/terraform.tfstate` に
なっていることで確認できる。xl 系でも VPC を分ける環境と分けない環境があり、
**ディレクトリ名だけで判断せず remote_state の key を見る**のが確実。

## 3. envs/msdev/40.platform のファイル

| ファイル | 役割 |
| --- | --- |
| `main.tf` | provider / variable / locals（`envs/msdev/main.tf` の配布コピー） |
| `sb_global_variables.tf` | フラグ定義（`global_variables/` の配布コピー） |
| `backend.tf` | この state の保存先（S3 バケットと key） |
| `remote_state.tf` | 他 state（network と ops）の outputs を読む定義 |
| `module_platform.tf` | `modules/platform` の呼び出し。値とフラグの指定 |
| `outputs.tf` | 他 state に公開する値 |

## 4. ms2-devacct の tfstate 数

**6 個**（`10.account-management` / `11.network` / `11.network_xldev` /
`12.network_msstg` / `20.account-global-resources` / `30.iam-human-user`）。

数え方: 番号付きディレクトリ = 1 state。`find accounts/ms2-devacct -name backend.tf | wc -l` で数えられる。

なお、このアカウントに同居する環境（msdev など）の state は `envs/` 側にあり、
backend の bucket が同じ `ms2-devacct-terraform-tfstate` になっている。

## 5. tenant_sandbox が作られる条件

`modules/platform/s3-tenant-sandbox.tf` の `local.create_sandbox_bucket`:

```hcl
create_sandbox_bucket = var.is_platform_resource && var.enable_sandbox_bucket
```

1. `is_platform_resource = true`（= `var.env == var.platform_env`。実体を持つ側の環境）
2. `enable_sandbox_bucket = true`（= `feature_flg` で msdev / xldev / uatdev / msstg）

両方を満たすのは **msdev と msstg** だけ。
xldev は 2 は満たすが 1 を満たさないので作られない。

## 6. xlprod1 での ms2-msprod-assets の差分

**出ない。**

`xlprod1` は `platform_env = msprod` なので `is_platform_resource = false`。
`modules/platform/s3-assets.tf` の `aws_s3_bucket.assets` は
`count = var.is_platform_resource ? 1 : 0` なので、この state では作られない。

このバケットは `envs/msprod/40.platform` の state が管理している。
**xlprod1 の画面には出ないが、msprod を変えると xlprod1 も影響を受ける**点に注意。

## 7. バケット名の組み立て

`modules/platform/alb.tf` の locals と `s3-tenant-sandbox.tf`:

```hcl
platform_prefix     = "${var.service_name}-${var.platform_env}"
sandbox_bucket_name = "${local.platform_prefix}-tenant-sandbox"
```

命名規則は `{service_name}-{env}-{resource-type}`。
sandbox は借りる側からも同じ名前で参照できるよう、`env` ではなく `platform_env` で組んでいる。

## 8. ECS の環境変数

**Terraform では変えられない。**

`modules/platform/ecs.tf` の `aws_ecs_task_definition` に
`lifecycle { ignore_changes = all }` が付いており、Terraform は初回作成しか行わない。
以降の中身はアプリ側リポジトリの taskdef で管理する。

ここを知らずに Terraform 側を直して「反映されない」とハマるのが典型パターン。
