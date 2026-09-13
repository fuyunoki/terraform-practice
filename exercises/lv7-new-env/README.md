# Lv7: 新環境を丸ごと足す（総合演習）

## 課題

新しい検証環境 `uatstg` を追加します。

要件:

- 所属アカウント: `ms2-devacct`
- `platform_env`: `msstg`（**自分では S3 / RDS を持たず msstg のものを借りる**）
- VPC: 専用のものを新規に作る（CIDR は既存とぶつからないもの）
- 作るディレクトリ: `40.platform` のみ（30.ops は msstg のものを借りる）
- 機能フラグ: 既存の xl 系と同じ扱い（sandbox バケットは作らない、ECS Exec は有効）

## やること

1. `accounts/ms2-devacct/` に VPC 用ディレクトリを作る
2. `envs/uatstg/main.tf` を作る
3. `envs/uatstg/40.platform/` 一式を作る
4. `global_variables/sb_global_variables.tf` のフラグを見直す
5. `atlantis.yaml` にプロジェクトを追加する
6. 共有ファイルを同期する
7. README.md の環境一覧表を更新する

## 詰まったら

既存の `xlstg1` が同じ構成（msstg を借りる、40.platform のみ）です。
まるごと真似できますが、**コピペで済ませずに 1 箇所ずつ「なぜこの値か」を確認**してください。

## 確認の問い

- CIDR は何にしましたか。ぶつかっていないことをどう確認しましたか
- `uatstg` で plan したとき、S3 バケットの差分は出ますか
- apply の順番はどうなりますか
- この PR で msstg の plan に差分は出ますか
