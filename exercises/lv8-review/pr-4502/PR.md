# PR #4502 監査ログ調査用ロールの追加と通知の調整

## 概要

監査ログを調査するための専用ロール `audit-investigator` を追加しました。
調査のたびに infra-admin を借りるのが手間なので、専用ロールを作ります。

また、ECS の CPU 使用率アラートが Slack でうるさいので、
共通モジュール側で通知対象から除外しました。

あわせて、全環境で有効になったフラグの整理も入れています。

## 影響環境

ms2-devacct アカウント（本番アカウントには影響しません）

## 変更ファイル

- modules/account_management/chatbot.tf（変更）
- accounts/ms2-devacct/30.iam-human-user/module_iam_human_user.tf（変更）
- global_variables/sb_global_variables.tf（変更）
