# Lv2: 依存をたどる

値が「どこから来てどこへ行くか」を追う練習です。

## 問題

1. `envs/msdev/40.platform` の `module.platform` に渡している `vpc_id` は、
   どのファイルのどの行で作られた値ですか。**3 ホップ以上**あるので全部書き出してください。

2. `envs/xldev/40.platform/remote_state.tf` の `ops` は `msdev/30.ops` を読んでいます。
   なぜ自分（xldev）の 30.ops ではないのですか。

3. `accounts/ms2-devacct/11.network/outputs.tf` から `output "db_security_group_id"` を
   削除したら、どこが壊れますか。`grep` で全部挙げてください。

4. `envs/msdev/43.platform_lambda/module_platform_lambda.tf` の `target_bucket_name` は
   remote_state を使わずにバケット名を組み立てています。
   なぜ remote_state を使わないのですか。デメリットは何ですか。

5. `envs/msprod/41.db_clusters` を apply するには、事前にどの state が apply 済みである
   必要がありますか。順番に並べてください。

6. `modules/ops/outputs.tf` の `web_acl_arn` を参照しているコードはありますか。
   無い場合、この output は消してよいですか。

## ヒント

```bash
grep -rn "outputs.vpc" envs
grep -rn "remote_state" envs/msdev
grep -rn "db_security_group_id" --include="*.tf" .
```
