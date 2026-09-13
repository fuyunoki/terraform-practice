# Atlantis の流れ

ローカルで `terraform apply` を叩く運用はしません。PR 上で実行します。

```
1. feature ブランチで .tf を修正
2. GitHub に PR を作成
3. Atlantis が変更ファイルを検知して terraform plan を自動実行（autoplan）
4. plan 結果が PR にコメントされる
5. レビュー・approve
6. PR コメントに「atlantis apply」と書く
7. apply が実行される
8. apply が終わってから PR をマージ
```

**apply → merge の順番**です（マージしてから apply ではない）。

## PR コメントで使うコマンド

| コマンド | 動作 |
| --- | --- |
| `atlantis plan` | 全プロジェクトの plan を再実行 |
| `atlantis plan -p msdev/40.platform` | プロジェクト名で指定（開発環境） |
| `atlantis plan -d envs/msprod/40.platform` | ディレクトリで指定（本番環境） |
| `atlantis apply` | approve 済みの全プロジェクトを apply |
| `atlantis apply -p msdev/40.platform` | 開発環境の個別 apply |
| `atlantis apply -d envs/msprod/40.platform` | 本番環境の個別 apply |

## なぜ開発は `-p`、本番は `-d` なのか

`atlantis.yaml` を見てください。本番・準本番のプロジェクトには `branch: /main/` が付いています。

```yaml
  - name: msprod/40.platform
    dir: envs/msprod/40.platform
    branch: /main/
```

この制約により、本番の autoplan は main ブランチへの PR でしか自動実行されません。
feature ブランチからは autoplan が起動しないため、`-d` でディレクトリを直接指定して手動実行します。
開発環境は autoplan が走るので、プロジェクト名（`-p`）で指定できます。

## modules を触ったときの影響

`when_modified` に `../../../modules/<module>/**/*.tf` が入っているので、
モジュールを 1 行直すと **そのモジュールを参照する全環境で plan が走ります。**

```yaml
    autoplan:
      when_modified:
        - "**/*.tf"
        - "../../../modules/platform/**/*.tf"
```

`grep -rl 'modules/platform' envs accounts` で影響範囲を先に確認してから直す癖をつけてください。

## atlantis.yaml を触るときの禁止事項

`when_modified` に `global_variables` のパスを足してはいけません。
フラグ 1 行の追加で全プロジェクトの plan が連鎖起動します。

```yaml
# NG
when_modified:
  - "**/*.tf"
  - "../../../global_variables/*.tf"   # ← 足さない
```

`global_variables` は symlink（この練習環境ではコピー）で各ディレクトリに存在するので、
`**/*.tf` で既に拾えています。

## target による回避は禁止

本番にまだ適用できない差分があるとき、`terraform apply -target` でリソースを
除外して乗り切るのは原則禁止です。手順書管理が必要になり、事故のもとになります。

代わりにフラグで本番をゲートします。

```hcl
enable_new_feature = contains(["msdev", "msstg"], var.env)  # 本番は false
```
