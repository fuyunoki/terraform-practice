# 演習

上から順にやります。各 `README.md` に課題、`answers/` に解答と解説があります。
**答えを見る前に、必ず自分でファイルを開いて探してください**。探す動作そのものが練習です。

| Lv | テーマ | 身につくこと |
| --- | --- | --- |
| lv1-read | 構造を読む | どこに何があるか。accounts と envs の違い |
| lv2-trace | 依存をたどる | remote_state / outputs / モジュール呼び出しの追い方 |
| lv3-flag | フラグを足す | 一部環境だけ有効にする正しいやり方 |
| lv4-add-resource | リソースを足す | modules と envs の書き分け、命名規則 |
| lv5-moved | moved ブロック | destroy を出さないリファクタ |
| lv6-lifecycle | lifecycle | Terraform 管理外の線引き |
| lv7-new-env | 新環境を足す | 1 環境を丸ごと作る（総合演習） |
| lv8-review | レビュー | 壊れた PR を指摘する |

## 進め方のルール

- AWS には繋がないので `terraform plan` は実行できません。
  代わりに「plan に何が出るか」を**言葉で書き出してから**解答を見てください。
- `global_variables/` や `envs/<env>/main.tf` を編集したら
  `bash tools/sync-shared.sh` を忘れずに。
