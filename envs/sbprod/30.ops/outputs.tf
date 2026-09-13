# 番号の大きいディレクトリ（40.platform / 41.db_clusters）から参照される値。
# ここを消す・名前を変えると参照側の plan が壊れる。
output "kms_key_arn" {
  value = module.ops.kms_key_arn
}

output "app_log_group_name" {
  value = module.ops.app_log_group_name
}

output "ecs_task_execution_role_arn" {
  value = module.ops.ecs_task_execution_role_arn
}

output "ecs_task_role_arn" {
  value = module.ops.ecs_task_role_arn
}

output "web_acl_arn" {
  value = module.ops.web_acl_arn
}
