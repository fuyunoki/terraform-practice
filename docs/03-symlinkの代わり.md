# symlink の代わり（この練習環境だけの事情）

## 実リポジトリの構造

実務のリポジトリでは、各 state ディレクトリの `main.tf` と `sb_global_variables.tf` は
**シンボリックリンク**になっています。

```
envs/msdev/main.tf                     ← 実体
envs/msdev/40.platform/main.tf         → ../main.tf へのリンク
envs/msdev/41.db_clusters/main.tf      → ../main.tf へのリンク
global_variables/sb_global_variables.tf ← 実体
envs/msdev/40.platform/sb_global_variables.tf → リンク
```

Terraform は「1 ディレクトリにある .tf を全部まとめて 1 つの設定」として読むため、
`var.env` や `local.feature_flg` を各ディレクトリで使うにはファイルがそこに存在する必要があります。
symlink はそのための仕組みです。

## この練習環境での代替

Windows では symlink の作成に開発者モードや管理者権限が必要で、環境差が出ます。
そのため **実体コピー + 同期スクリプト**にしています。

```bash
bash tools/sync-shared.sh          # 配布元 → 各ディレクトリへコピー
bash tools/sync-shared.sh --check  # ズレの検出（CI 相当）
```

配布元（編集してよいファイル）:

- `envs/<env>/main.tf`
- `accounts/<account>/main.tf`
- `global_variables/sb_global_variables.tf`
- `global_variables/account_global_variables.tf`

配布先（直接編集しない）:

- `envs/<env>/<NN.dir>/main.tf` と `sb_global_variables.tf`
- `accounts/<acct>/<NN.dir>/main.tf` と `account_global_variables.tf`

## 演習中の注意

フラグを 1 つ足す演習（Lv3 など）では、
`global_variables/sb_global_variables.tf` を直したあとに **必ず同期**してください。
同期を忘れると、配布先の古いファイルが残って挙動が食い違います。

実リポジトリでは symlink なので、この手順は不要です（編集した瞬間に全ディレクトリに効きます）。
つまり **同期忘れは、この練習環境だけの罠**です。
