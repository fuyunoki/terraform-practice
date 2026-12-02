#!/usr/bin/env bash
# Claudeレビューの入力（input.md）を作る。GHAのワークフローから、Claudeを起動する前に実行する。
#
# 必要な環境変数
#   PR                  レビューするPRの番号
#   GH_TOKEN            gh コマンドが使うトークン（GHAなら github.token）
#   GITHUB_REPOSITORY   「組織名/リポジトリ名」（GHAなら自動で入る）
# 任意の環境変数
#   ATLANTIS_BOT_LOGIN  Atlantisがplan結果を投稿するアカウント名（既定：atlantis-bot。要確認）
#   INPUT_DIR           出力先（既定：/tmp/claude-review）
#   STATIC_RESULTS_DIR  静的ツールの結果を置くフォルダ（既定：$INPUT_DIR/static）
#                       ツールごとに「ツール名.txt」で置く。フォルダがない、または空なら「なし」と書く

set -euo pipefail

: "${PR:?PR を指定してください}"
: "${GITHUB_REPOSITORY:?GITHUB_REPOSITORY を指定してください}"
ATLANTIS_BOT_LOGIN="${ATLANTIS_BOT_LOGIN:-atlantis-bot}"
INPUT_DIR="${INPUT_DIR:-/tmp/claude-review}"
STATIC_RESULTS_DIR="${STATIC_RESULTS_DIR:-$INPUT_DIR/static}"
PYTHON="${PYTHON:-python3}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# 観点の一覧（review-points.toml）が正しく読めるかを先に確認する。だめなら、Claudeを起動する前にここで止める
CLAUDE_PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(cd "$SCRIPT_DIR/../../.." && pwd)}" \
  "$PYTHON" "$SCRIPT_DIR/../hooks/check_review.py" validate

mkdir -p "$INPUT_DIR"
{
  echo "## PR情報"
  gh pr view "$PR" --repo "$GITHUB_REPOSITORY" --json number,title,body \
    --jq '"PR番号: \(.number)\nタイトル: \(.title)\n本文:\n\(.body)"'
  echo
  echo "## コード差分"
  gh pr diff "$PR" --repo "$GITHUB_REPOSITORY"
  echo
  echo "## plan結果"
  gh api --paginate "repos/$GITHUB_REPOSITORY/issues/$PR/comments" \
    --jq ".[] | select(.user.login == \"$ATLANTIS_BOT_LOGIN\") | .body"
  echo
  echo "## 静的ツールの結果"
  found=""
  for result in "$STATIC_RESULTS_DIR"/*.txt; do
    [ -f "$result" ] || continue
    found="yes"
    echo "### $(basename "$result" .txt)"
    cat "$result"
    echo
  done
  [ -n "$found" ] || echo "なし"
} > "$INPUT_DIR/input.md"

echo "作成しました：$INPUT_DIR/input.md"
