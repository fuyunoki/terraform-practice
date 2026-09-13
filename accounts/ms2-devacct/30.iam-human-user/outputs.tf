output "operator_role_arn" {
  value = module.iam_human_user.operator_role_arn
}

output "readonly_role_arn" {
  value = module.iam_human_user.readonly_role_arn
}
