# terraform 練習リポジトリ

実務で扱う「複数 AWS アカウント × 各アカウントに複数環境」の Terraform リポジトリを、
学習用に縮小して再現したものです。**AWS には接続しません。**コードを読む・直す練習に使います。

## この環境でできること / できないこと

| できること | できないこと |
| --- | --- |
| 構造を読んで「どのファイルを直せばいいか」を判断する | `terraform apply`（AWS アカウントを繋いでいない） |
| フラグ・モジュール・remote_state の依存を追う | 実リソースの作成・課金 |
| リソース名・IAM ポリシーの書き方を覚える | plan 差分の実物確認 |
| PR レビュー観点で他人のコードを指摘する | Atlantis の実行 |

`terraform` コマンドは無くても進められます。入れる場合は `docs/05-チートシート.md` を参照。

## ディレクトリ構成

```
accounts/            AWS アカウント単位のリソース（VPC / ECR / GuardDuty / 人の IAM）
envs/                環境単位のリソース（ECS / S3 / CloudFront / RDS）
modules/             accounts・envs から呼ばれる共通の設計図
global_variables/    全環境で共有するフラグ定義
tools/               共有ファイル（main.tf など）の配布スクリプト
exercises/           段階別の演習（Lv1〜Lv8）
docs/                解説
atlantis.yaml        どのファイル変更がどの plan を起動するかの定義
```

## アカウントと環境の一覧

1 つの AWS アカウントに複数の環境が同居しています。ここが最初のつまずきポイントです。

| アカウント | 同居する環境 | 種別 |
| --- | --- | --- |
| `ms2-devacct` | msdev / xldev / uatdev / msstg / xlstg1 | 開発 |
| `ms2-prodacct` | msprod / xlprod1 / demo | 本番（demo は準本番） |
| `sb-prodacct` | sbprod | 本番 |

| 種別 | 環境 |
| --- | --- |
| 本番 | msprod / xlprod1 / sbprod |
| 準本番 | demo |
| 開発 | 上記以外すべて |

## 環境ごとのリソース保有関係（platform_env）

`platform_env` が自分と同じ環境だけが実体（S3 バケット・RDS）を持ち、
違う環境はそれを借りて動きます。

| 環境 | platform_env | 実体を持つか | 使う VPC |
| --- | --- | --- | --- |
| msdev | msdev | 持つ | `accounts/ms2-devacct/11.network` |
| xldev | msdev | 借りる | `accounts/ms2-devacct/11.network_xldev` |
| uatdev | msdev | 借りる | `accounts/ms2-devacct/11.network`（msdev と共有） |
| msstg | msstg | 持つ | `accounts/ms2-devacct/12.network_msstg` |
| xlstg1 | msstg | 借りる | `accounts/ms2-devacct/12.network_msstg`（共有） |
| msprod | msprod | 持つ | `accounts/ms2-prodacct/11.network` |
| xlprod1 | msprod | 借りる | `accounts/ms2-prodacct/11.network_xlprod1` |
| demo | demo | 持つ | `accounts/ms2-prodacct/11.network`（共有） |
| sbprod | sbprod | 持つ | `accounts/sb-prodacct/11.network` |

## 番号付きディレクトリ（= state の分割単位）

1 ディレクトリ = 1 つの tfstate です。番号は依存の順序を表し、
**数値の大きい方から小さい方だけを参照できます**（逆は禁止）。

| ディレクトリ | 中身 |
| --- | --- |
| `10.account-management` | GuardDuty / SecurityHub / Budget / Backup |
| `11.network` `12.network_*` | VPC / サブネット / Security Group |
| `20.account-global-resources` | ECR / SES / SSM（機密値の箱） |
| `30.iam-human-user` | 人が使う IAM ロール |
| `30.ops` | KMS / WAF / ECS 用 IAM ロール / ロググループ |
| `40.platform` | ALB / ECS / S3 / CloudFront |
| `41.db_clusters` | Aurora クラスター |
| `43.platform_lambda` | バッチ Lambda |

## 最初にやること

1. `docs/00-はじめに.md` を読む（読む順番が書いてあります）
2. `exercises/lv1-読む/README.md` から順に進める

## 共有ファイルの同期（重要）

実リポジトリでは `main.tf` と `sb_global_variables.tf` は symlink ですが、
このリポジトリでは実体コピーです。**配布元を編集したら必ず同期してください。**

```bash
bash tools/sync-shared.sh          # 配布する
bash tools/sync-shared.sh --check  # ズレていないか確認する
```

PowerShell の場合:

```powershell
.\tools\sync-shared.ps1
.\tools\sync-shared.ps1 -Check
```

配布元（＝編集してよいファイル）は次の 3 つだけです。

- `envs/<env>/main.tf`
- `accounts/<account>/main.tf`
- `global_variables/*.tf`

## 別の PC でクローンして使う

```bash
git clone https://github.com/fuyunoki/terraform-practice.git
cd terraform-practice
bash tools/sync-shared.sh --check   # 「OK」と出れば同じ環境になっている
```

- 配布コピー（各ディレクトリの `main.tf` など）もリポジトリに含めているので、クローンしただけで完成した状態になります。
- 改行コードは `.gitattributes` で LF に固定しています。`--check` で DRIFT が出た場合は `bash tools/sync-shared.sh` を実行してください。
- 必要なのは Git（Git Bash を含む）だけです。AWS アカウントと Terraform は不要です。
