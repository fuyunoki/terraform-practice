#!/usr/bin/env bash
# =============================================================================
# 共有ファイルを各 state ディレクトリに配る
#
# 実リポジトリでは main.tf / sb_global_variables.tf は symlink になっている。
# Windows では symlink の作成に権限が要るため、この練習リポジトリでは
# 「実体コピー ＋ 同期スクリプト」で同じ状態を再現している。
#
#   bash tools/sync-shared.sh          … 配布する
#   bash tools/sync-shared.sh --check  … ズレていないか確認する（配布はしない）
#
# 編集してよいのは配布元だけ:
#   envs/<env>/main.tf
#   accounts/<acct>/main.tf
#   global_variables/*.tf
# =============================================================================
set -euo pipefail
cd "$(dirname "$0")/.."

CHECK=0
[ "${1:-}" = "--check" ] && CHECK=1

drift=0

copy() {
  local src=$1 dst=$2
  if [ "$CHECK" = "1" ]; then
    if ! cmp -s "$src" "$dst" 2>/dev/null; then
      echo "DRIFT: $dst (元: $src)"
      drift=1
    fi
  else
    cp "$src" "$dst"
  fi
}

# envs/<env>/<NN.dir>/
for envdir in envs/*/; do
  env=$(basename "$envdir")
  for d in "$envdir"[0-9][0-9].*/; do
    [ -d "$d" ] || continue
    copy "envs/$env/main.tf" "$d/main.tf"
    copy "global_variables/sb_global_variables.tf" "$d/sb_global_variables.tf"
  done
done

# accounts/<acct>/<NN.dir>/
for acctdir in accounts/*/; do
  acct=$(basename "$acctdir")
  for d in "$acctdir"[0-9][0-9].*/; do
    [ -d "$d" ] || continue
    copy "accounts/$acct/main.tf" "$d/main.tf"
    copy "global_variables/account_global_variables.tf" "$d/account_global_variables.tf"
  done
done

if [ "$CHECK" = "1" ]; then
  if [ "$drift" = "0" ]; then
    echo "OK: 配布済みファイルは配布元と一致している"
  else
    echo "配布元を編集したら bash tools/sync-shared.sh を実行すること"
    exit 1
  fi
else
  echo "同期しました"
fi
