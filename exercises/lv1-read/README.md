# Lv1: 構造を読む

`grep` と `ls` だけで答えられます。ファイルを開いて確認してから答えを書いてください。

## 問題

1. `msdev` 環境の VPC はどのファイルで定義されていますか（ディレクトリのフルパス）。
   なぜ `envs/msdev/` の下に無いのですか。

2. `xldev` 環境の VPC はどこですか。`uatdev` 環境の VPC はどこですか。
   2 つの答えが違う理由を説明してください。

3. `envs/msdev/40.platform/` にあるファイルを列挙し、それぞれの役割を 1 行で説明してください。

4. `ms2-devacct` アカウントには何個の tfstate がありますか。数え方も答えてください。

5. `modules/platform/s3-tenant-sandbox.tf` の `tenant_sandbox` バケットは
   どの環境で作られますか。条件を 2 つとも挙げてください。

6. `xlprod1` 環境で `terraform plan` を実行したとき、
   S3 バケット `ms2-msprod-assets` の差分は出ますか。理由も答えてください。

7. `ms2-msdev-tenant-sandbox` というバケット名は、どのコードから組み立てられていますか。
   命名規則を答えてください。

8. ECS タスクのコンテナに渡す環境変数を変えたい。Terraform のどのファイルを直しますか。

## ヒント

```bash
grep -rn "aws_vpc" --include="*.tf" .
grep -rln "modules/network" accounts
ls envs/msdev/40.platform
find accounts/ms2-devacct -name backend.tf
```
