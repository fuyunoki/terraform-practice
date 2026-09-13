output "kms_key_arn" {
  value = aws_kms_key.main.arn
}

output "kms_key_id" {
  value = aws_kms_key.main.key_id
}

output "app_log_group_name" {
  value = aws_cloudwatch_log_group.app.name
}

output "ecs_task_execution_role_arn" {
  value = aws_iam_role.ecs_task_execution.arn
}

output "ecs_task_role_arn" {
  value = aws_iam_role.ecs_task.arn
}

output "web_acl_arn" {
  value = var.enable_waf ? aws_wafv2_web_acl.main[0].arn : null
}
