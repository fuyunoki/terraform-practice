# Lv7 解答

## 1. VPC ディレクトリ

`accounts/ms2-devacct/12.network_uatstg/` を作る。
（msstg 系のネットワークが `12.` 番台なので、そろえる）

ファイル:

- `backend.tf` … key を `accounts/12.network_uatstg/terraform.tfstate` にする
- `module_network.tf` … `env = "uatstg"`、`vpc_cidr = "10.3.0.0/16"`
- `outputs.tf` … 既存の network ディレクトリからコピー（内容は同じ）
- `main.tf` / `account_global_variables.tf` … 同期スクリプトが配る

```hcl
# accounts/ms2-devacct/12.network_uatstg/backend.tf
terraform {
  backend "s3" {
    bucket         = "ms2-devacct-terraform-tfstate"
    key            = "accounts/12.network_uatstg/terraform.tfstate"
    region         = "ap-northeast-1"
    dynamodb_table = "ms2-devacct-terraform-lock"
    encrypt        = true
  }
}
```

**CIDR の確認方法:**

```bash
grep -rn "vpc_cidr" accounts
```

既存は 10.0（msdev）/ 10.1（xldev）/ 10.2（msstg）/ 10.10（msprod）/
10.11（xlprod1）/ 10.20（sbprod）。`10.3.0.0/16` なら衝突しない。

## 2. envs/uatstg/main.tf

`envs/xlstg1/main.tf` をコピーして 3 箇所を変える。

```hcl
variable "env" {
  type    = string
  default = "uatstg"          # ← 変える
}

variable "platform_env" {
  type    = string
  default = "msstg"           # ← xlstg1 と同じ（msstg を借りる）
}

variable "parameter_store_prefix" {
  type    = string
  default = "/ms2/uatstg"     # ← 変える
}
```

`account_name` は `ms2-devacct` のまま、`service_name` は `ms2` のまま。

## 3. envs/uatstg/40.platform/

`envs/xlstg1/40.platform/` をコピーして backend の key と remote_state の network key を変える。

```hcl
# backend.tf
key = "uatstg/40.platform/terraform.tfstate"

# remote_state.tf（network）
key = "accounts/12.network_uatstg/terraform.tfstate"

# remote_state.tf（ops）はそのまま msstg/30.ops を読む
key = "msstg/30.ops/terraform.tfstate"
```

`module_platform.tf` は **1 文字も変えなくてよい**。
環境差はすべて `var.env` とフラグ経由で解決されるため。ここが「正しく作られたリポジトリ」の
利点で、逆に環境名がハードコードされていたら全部直す羽目になる。

## 4. フラグの見直し

`global_variables/sb_global_variables.tf` を開いて、`uatstg` を入れるべきリストを判断する。

```hcl
    # 開発系なので TTL は有効のまま（本番リストに入れない）→ 変更不要
    enable_ttl = !contains(["msprod", "xlprod1", "sbprod", "demo"], var.env)

    # sandbox は借りる側なので作られない（is_platform_resource = false）→ 変更不要
    enable_sandbox_bucket = contains(["msdev", "xldev", "uatdev", "msstg"], var.env)
```

```hcl
  development_mode_flg = {
    # ここには追加が必要
    enable_ecs_exec = contains(["msdev", "xldev", "uatdev", "msstg", "xlstg1", "uatstg"], var.env)
  }
```

```hcl
  enable_flg = {
    # 借りる側なのでバッチは動かさない → 除外リストに追加
    enable_batch = !contains(["xldev", "xlstg1", "xlprod1", "uatdev", "uatstg"], var.env)
  }
```

**ここが新環境追加で一番漏れるところ。**
`grep -n "contains(" global_variables/sb_global_variables.tf` で全リストを洗い出し、
1 つずつ「この環境はどちら側か」を判断する。

## 5. atlantis.yaml

```yaml
  - name: ms2-devacct/12.network_uatstg
    dir: accounts/ms2-devacct/12.network_uatstg
    autoplan:
      when_modified:
        - "**/*.tf"
        - "../../../modules/network/**/*.tf"
    enabled: true
  - name: uatstg/40.platform
    dir: envs/uatstg/40.platform
    autoplan:
      when_modified:
        - "**/*.tf"
        - "../../../modules/platform/**/*.tf"
    enabled: true
```

開発環境なので `branch: /main/` は付けない。

## 6. 同期

```bash
bash tools/sync-shared.sh
bash tools/sync-shared.sh --check
```

## 確認の問いの答え

**S3 バケットの差分は出るか:**
出ない。`platform_env = msstg` ≠ `env = uatstg` なので `is_platform_resource = false`。
assets も sandbox も作られない。CloudFront・ALB・ECS だけが作られる。

**apply の順番:**

```
1. accounts/ms2-devacct/12.network_uatstg   （VPC）
2. envs/uatstg/40.platform                   （msstg/30.ops は既に apply 済み）
```

**msstg の plan に差分は出るか:**

`global_variables/sb_global_variables.tf` を編集しているので、
**全環境の plan が走る**（配布ファイルが変わるため）。
ただし msstg 向けの条件式の評価結果は変わらないので、**差分は出ない**（plan は no-op）。

「plan が走る」と「差分が出る」は別。ここを混同すると
「フラグを 1 行足しただけなのに全環境で plan が走った」と慌てることになる。
