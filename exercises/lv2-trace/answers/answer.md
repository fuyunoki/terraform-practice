# Lv2 解答

## 1. vpc_id の出どころ（4 ホップ）

```
1. modules/network/vpc.tf
     resource "aws_vpc" "main" {}                      ← 実体
2. modules/network/outputs.tf
     output "vpc" { value = aws_vpc.main.id }          ← モジュールの外へ
3. accounts/ms2-devacct/11.network/outputs.tf
     output "vpc" { value = module.network.vpc }       ← state の外へ
4. envs/msdev/40.platform/remote_state.tf
     data "terraform_remote_state" "network"           ← 別 state を読む
5. envs/msdev/40.platform/module_platform.tf
     vpc_id = data.terraform_remote_state.network.outputs.vpc
```

`output` が 2 段あるのがポイント。
モジュールの output（2）と、state の output（3）は別物で、**両方書かないと外から見えない**。

## 2. xldev が msdev の 30.ops を読む理由

xldev は `envs/xldev/` に `30.ops` ディレクトリを持っていない（= KMS キーも ECS 用ロールも作らない）。
xl 系は「同じ基盤の上で別テナントを検証する環境」なので、
KMS キーやロールは platform_env（msdev）のものを共有して使う。

`envs/xldev/main.tf` の `platform_env = "msdev"` と対応している。

## 3. output "db_security_group_id" を消すと壊れる場所

```bash
grep -rn "db_security_group_id" envs
```

- `envs/msdev/41.db_clusters/module_db_cluster.tf`
- `envs/msstg/41.db_clusters/module_db_cluster.tf`
- `envs/msprod/41.db_clusters/module_db_cluster.tf`
- `envs/sbprod/41.db_clusters/module_db_cluster.tf`

これらの plan が「参照先の output が存在しない」でエラーになる。
**output は他 state から見える公開 API**。消す・改名する前に必ず grep する。

## 4. target_bucket_name を名前で組み立てている理由

```hcl
target_bucket_name = "${local.platform_prefix}-assets"
```

- remote_state を増やすと、参照先が未 apply の環境で plan が通らなくなる
- ディレクトリ間の依存が増えるほど apply の順番制約が厳しくなる

命名規則が決まっているので、ARN やバケット名は文字列で組み立てられる。

**デメリット:** 参照先のバケット名を変えても、この文字列は自動では変わらない。
名前を変えるときは `grep` で追随漏れを探す必要がある（コードの結合が弱い代わりに人が担保する）。

## 5. envs/msprod/41.db_clusters の apply に必要な順番

```
1. accounts/ms2-prodacct/11.network       （VPC / サブネット / SG）
2. envs/msprod/30.ops                     （KMS キー）
3. envs/msprod/41.db_clusters
```

`remote_state.tf` が読んでいる state をそのまま並べればよい。
番号が小さいものほど先、が原則。

## 6. web_acl_arn の参照

現時点では参照している場所はない（`grep -rn "web_acl_arn" envs accounts` で 30.ops の outputs.tf のみ）。

だが **消してよいとは限らない**。

- output を消すこと自体は plan 上は安全（誰も参照していないので）
- ただし他の人が作業中のブランチで参照しているかもしれない
- 将来 CloudFront に WAF を紐づける時に使う想定で置かれている可能性がある

実務では「消せるか」より「消す必要があるか」を先に考える。
必要がないなら触らないのが正解。
