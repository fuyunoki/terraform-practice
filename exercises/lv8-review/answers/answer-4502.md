# PR #4502 の指摘（全 9 件）

## 1. 共通モジュールにサービス固有の除外条件を足している【C-3b】

`modules/account_management/chatbot.tf`

```hcl
{ suffix = "-ecsite-QueueDepth" },
{ suffix = "-querydb-SlowQuery" },
```

**問題:** `account_management` は**全アカウントに適用される共通モジュール**。
そこに特定サービス（ecsite / querydb）都合の除外条件が増えていくと、

- 条件を足すたびに全アカウントへ影響が出る
- 他サービスが通知をカスタマイズしたいときに、この除外条件が邪魔をする
- 「全アカウントで絶対必要なもの」だけを置く場所というルールが崩れる

除外条件が増えてきたこと自体が「このリソースを共通モジュールに置いているのが設計ミス」の
サイン。サービス固有の通知制御は各サービスのモジュール・環境ディレクトリ側へ移す。

**当面の対応:** 除外リストを variable で外から渡せるようにし、
`accounts/<acct>/10.account-management/` 側で指定する。

## 2. MFA 必須を外している【C-8 / セキュリティ】

```hcl
require_mfa = false
```

PR の説明にこの変更の記載がない。
人が使うロールの MFA 必須を外すのは独立したセキュリティ判断であり、
この PR の目的（調査用ロールの追加）とは無関係。

**指摘:** 意図的か確認する。意図的ならこの PR から分離し、理由を書いて別途承認を得る。
意図的でないなら戻す。**説明できない差分を混ぜない**のが原則。

## 3. 既存ロールで代替できないか検討されていない【C-8b】

```hcl
resource "aws_iam_role" "audit_investigator" { ... }
```

PR の説明は「調査のたびに infra-admin を借りるのが手間」。
これは**一時的・例外的な操作**そのもので、`infra-admin` の想定用途に一致する。

**確認すること:**

- その操作は一時的か、恒常的な運用手順として定着しているか
- 恒常的なら `operator` に権限を足す形で対応できないか
- 一時的なら `infra-admin` のままで問題ないのでは
- 専用ロールを認めると「次も同じ理由で作れる」前例になる

新規ロールを作るなら、PR 説明に
「なぜ既存ロールでは対応できないのか」「一時的か恒常的か（一時的ならいつ削除するか）」を書かせる。

## 4. リソースを置く場所が違う【C-2】

`accounts/ms2-devacct/30.iam-human-user/module_iam_human_user.tf` に
`resource` を直接書いている。

このディレクトリはモジュールを呼ぶ場所で、IAM ロールの定義は
`modules/iam_human_user/` にある。
ロールを 1 つだけ環境ディレクトリに直書きすると、
「ロールの定義がどこにあるか」が 2 箇所に割れて保守できなくなる。

**直し方:** `modules/iam_human_user/` に `enable_audit_investigator` の variable と
リソースを追加し、`accounts/` 側ではフラグを渡すだけにする。

## 5. ワイルドカード権限【C-8 / 3-2】

```hcl
Action = ["s3:*", "logs:*", "sts:AssumeRole"]
Resource = ["*"]
```

- `s3:*` は `DeleteBucket` を含む。調査（読む）だけなら `s3:GetObject` と
  `s3:ListBucket` で足りる
- `logs:*` も同様。`logs:GetLogEvents` / `logs:FilterLogEvents` / `logs:Describe*` で足りる
- **`sts:AssumeRole` は権限昇格につながるため原則禁止**。
  このロールから他のロールへ渡り歩けてしまい、監査ロールとして成立しない
- `Resource = ["*"]` は対象バケット・ロググループに絞る

## 6. IAM ポリシーの書き方が既存パターンから外れている【C-9】

このリポジトリでは `data "aws_iam_policy_document"` を使う書き方で統一されている
（`modules/iam_human_user/role_operator.tf` 参照）。
この PR だけ `jsonencode` の直書きになっており、
条件分岐（`dynamic "statement"`）も使えない形になっている。

## 7. 全環境 true のフラグが残っている【C-13】

```hcl
# 全環境で有効になったので true にしました
enable_secretlog = true
```

制御していないフラグは意味がない。むしろ
「どこかの環境では false かもしれない」と読む人に思わせる分だけ有害。

**直し方:** フラグを削除し、対応するリソース側の条件分岐ごと削除して常に有効な形に書き直す。
「将来 false に戻す可能性がある」なら残してよいが、その理由を `# NOTE:` で明記する。

## 8. 実質全環境 true のフラグを列挙で書いている【C-13】

```hcl
enable_audit_investigation = contains(["msdev", "msstg", "msprod", "xlprod1", "sbprod", "demo", "xldev", "uatdev", "xlstg1"], var.env)
```

全 9 環境が列挙されており、`true` と書いているのと同じ。
しかも新環境を追加したときに**ここへの追記が漏れて、その環境だけ無効になる**。

**直し方:** 分岐が不要ならフラグごと削除する。
一部を除外したいなら、除外側を書く（`!contains([...], var.env)`）方が
新環境追加時に安全側（デフォルト有効）に倒れる。

どちらに倒すべきかは機能の性質で決める。
「知らない環境で勝手に有効になると困る機能」なら列挙のままが正しい場合もあるので、
その場合は `# NOTE:` で理由を書く。

## 9（補足）PR の影響範囲の記載が誤っている

「ms2-devacct アカウント（本番アカウントには影響しません）」とあるが、
`modules/account_management/chatbot.tf` と `global_variables/sb_global_variables.tf` は
**全アカウント・全環境に影響する**。

PR 説明の影響範囲が誤っていると、レビュアーも本番 plan の確認を省いてしまう。
`grep -rln "modules/account_management" accounts` で影響範囲を確認させる。
