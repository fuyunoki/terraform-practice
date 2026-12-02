"""サブエージェントが終わる直前に、出力を確認するフック（SubagentStop）。

使い方: check_review.py viewpoint | free | validate

- viewpoint（観点レビュー）: 全観点を判定したか、根拠が実在するかを確認する
- free（自由レビュー）: 根拠が実在するかだけを確認する
- validate: 観点の一覧（review-points.toml）が正しく読めるかを確認する。
  Claudeを起動する前に build_input.sh から呼ぶ。問題があればエラーで終わる

足りなければ decision=block で差し戻し、理由をサブエージェントに伝える。
"""

import json
import os
import re
import sys
import tomllib

INPUT_FILE = os.environ.get("CLAUDE_REVIEW_INPUT", "/tmp/claude-review/input.md")
PROJECT_DIR = os.environ.get("CLAUDE_PROJECT_DIR", ".")
POINTS_FILE = os.path.join(PROJECT_DIR, ".github", "claude-review", "review-points.toml")
JUDGEMENTS = {"OK", "NG", "人間の確認が必要"}
REQUIRED_KEYS = ("番号", "名前", "確認すること")


def load_ids(path=POINTS_FILE):
    """観点の番号の一覧を返す。形が崩れていれば ValueError を出す。"""
    with open(path, "rb") as f:
        points = tomllib.load(f).get("観点", [])
    errors, ids = [], []
    for i, point in enumerate(points, 1):
        for key in REQUIRED_KEYS:
            if not str(point.get(key, "")).strip():
                errors.append(f"{i}番目の観点に「{key}」がありません")
        point_id = str(point.get("番号", "")).strip()
        if point_id in ids:
            errors.append(f"番号 {point_id} が重複しています")
        ids.append(point_id)
    if not points:
        errors.append("観点が1つもありません")
    if errors:
        raise ValueError("\n".join(errors))
    return ids


def normalize(text):
    """空白の違いで一致しなくならないよう、連続する空白を1つにまとめる。"""
    return re.sub(r"\s+", " ", text).strip()


def read_text(path):
    try:
        with open(path, encoding="utf-8") as f:
            return f.read()
    except OSError:
        return ""


def last_message(hook_input):
    """サブエージェントの最後の返答を取り出す。"""
    message = hook_input.get("last_assistant_message")
    if message:
        return message
    path = hook_input.get("agent_transcript_path") or ""
    text = ""
    for line in read_text(path).splitlines():
        try:
            entry = json.loads(line)
        except ValueError:
            continue
        if entry.get("type") != "assistant":
            continue
        for block in entry.get("message", {}).get("content", []):
            if isinstance(block, dict) and block.get("type") == "text":
                text = block.get("text", "")
    return text


def parse_json(text):
    """返答からJSONの部分を取り出す。"""
    start, end = text.find("{"), text.rfind("}")
    if start < 0 or end < start:
        return None
    try:
        return json.loads(text[start:end + 1])
    except ValueError:
        return None


def missing_points(result):
    """review-points.toml の観点のうち、判定されていないものを返す。"""
    ids = load_ids()
    judged = set()
    for item in result.get("観点ごとの結果", []):
        name = str(item.get("観点", "")).split()
        if name and item.get("判定") in JUDGEMENTS:
            judged.add(name[0])
    return [i for i in ids if i not in judged]


def missing_evidence(result):
    """根拠のコードが、入力にもリポジトリのファイルにも見つからない指摘を返す。"""
    input_text = normalize(read_text(INPUT_FILE))
    missing = []
    for item in result.get("指摘一覧", []):
        place = item.get("該当箇所", {})
        code = normalize(str(place.get("コード", "")))
        file_text = normalize(read_text(os.path.join(PROJECT_DIR, str(place.get("ファイル", "")))))
        if not code or (code not in input_text and code not in file_text):
            missing.append(f"{item.get('観点', '')}：{place.get('ファイル', '')} 「{place.get('コード', '')}」")
    return missing


def block(reason):
    print(json.dumps({"decision": "block", "reason": reason}, ensure_ascii=False))
    sys.exit(0)


def validate():
    try:
        load_ids()
    except (OSError, ValueError, tomllib.TOMLDecodeError) as e:
        print(f"観点の一覧（{POINTS_FILE}）に問題があります：\n{e}", file=sys.stderr)
        sys.exit(1)


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else "free"
    if mode == "validate":
        validate()
        return
    result = parse_json(last_message(json.load(sys.stdin)))
    if result is None:
        block("最後の返答を、決められた形式のJSONだけにしてください。")

    reasons = []
    if mode == "viewpoint":
        points = missing_points(result)
        if points:
            reasons.append("次の観点が判定されていません。判定してください：" + "、".join(points))
    evidence = missing_evidence(result)
    if evidence:
        reasons.append(
            "次の指摘の根拠のコードが、入力にもリポジトリのファイルにも見つかりません。"
            "実在するコードを1行そのまま書くか、指摘を取り下げてください：" + " / ".join(evidence)
        )
    if reasons:
        block("\n".join(reasons))


if __name__ == "__main__":
    main()
