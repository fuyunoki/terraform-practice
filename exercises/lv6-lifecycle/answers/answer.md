# Lv6 解答

## 課題 1

**1. task_definition の `ignore_changes = all`**

タスク定義の中身（イメージタグ・環境変数・CPU/メモリ）はアプリ側リポジトリの
taskdef で管理し、デプロイのたびに新しいリビジョンが作られる。
Terraform が中身を持つと、apply のたびに「デプロイ後の状態」を古い定義に戻そうとして差分が出続ける。
そこで Terraform は「最初の 1 個を作る」だけの役割にしている。

**2. ecs_service の 4 項目**

| 項目 | 書き換える主体 |
| --- | --- |
| `desired_count` | AutoScaling |
| `task_definition` | CodeDeploy（デプロイのたびに新リビジョンを指す） |
| `load_balancer` | CodeDeploy（Blue/Green で転送先を入れ替える） |
| `capacity_provider_strategy` | 運用側の調整 |

いずれも Terraform 以外が正当に書き換える値。無視しないと毎回差分が出る。

**3. prevent_destroy**

Aurora を消すとデータが戻らない。destroy が発生する変更を入れると
apply がエラーで止まる安全装置。
「エラーが出た = 何か間違っている」のサインなので、外して通すのではなく理由を調べる。

## 課題 2

| # | 答え |
| --- | --- |
| A | **コードでは変えない。** `desired_count` は `ignore_changes` 対象。AutoScaling の設定（`autoscaling_min_capacity`）を変えるか、運用側で調整する。`envs/msdev/40.platform/module_platform.tf` の `backend_desired_count` を変えても plan に差分は出ない |
| B | **Terraform ではできない。** アプリ側リポジトリの taskdef を直す。`ignore_changes = all` |
| C | `prevent_destroy = true` で止まる。`envs/msdev` の `development_mode_flg.disable_deletion_protection` は AWS 側の削除保護の話であって、`prevent_destroy` とは別物。消すなら prevent_destroy を一時的に外す PR を出し、レビューを受けてから行う |
| D | **Terraform ではできない（やってはいけない）。** `ignore_changes = [value]` なので、コードに新しい値を書いても反映されない。そもそも機密値を `.tf` に書かない。AWS コンソールまたは CLI で直接更新する |
| E | `development_mode_flg.enable_ecs_exec` が msdev で true なので、既に `enable_execute_command = true` になっている。AWS CLI の `aws ecs execute-command` で入れる |

## 課題 3

```hcl
resource "aws_cloudfront_distribution" "main" {
  ...

  # NOTE: 独自ドメインの割り当てはドメイン管理チームがコンソールで行う運用のため、
  #       Terraform では aliases を管理しない（管理すると毎回差分が出る）。
  lifecycle {
    ignore_changes = [aliases]
  }
}
```

**レビューで求められるもの:**

- `ignore_changes` を追加するときは **なぜ Terraform 管理外にするのかを `# NOTE:` で明記する**
  （このリポジトリのコメント規約）
- 「誰が代わりに管理するのか」が書かれていること。
  書かれていないと、将来の担当者が「消してよい設定」と誤解する
- `ignore_changes = all` になっていないこと（必要な属性だけを指定する）

## 課題 4

**指摘 1: `ignore_changes = all` は広すぎる**

S3 バケットの設定（タグ、名前、その他の属性）すべてが Terraform の管理外になる。
「何を管理していて何を管理していないか」が分からなくなり、
コードを読んでも実態が分からない状態になる。無視する属性は個別に指定する。

**指摘 2: 理由の NOTE が無い**

なぜ管理外にするのかが書かれていない。
`ignore_changes` は「Terraform 管理範囲の線引き」という設計判断なので、必ず理由を残す。

**指摘 3: そもそも何を解決したいのかを確認する**

「毎回差分が出るから消したい」なら、差分の原因を先に調べるべき。
手動変更が原因なら、コード側に取り込むのが正しい対応かもしれない。
`ignore_changes` は差分を隠す道具ではない。
