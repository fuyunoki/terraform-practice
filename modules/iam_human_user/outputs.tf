output "operator_role_arn" {
  value = aws_iam_role.operator.arn
}

output "readonly_role_arn" {
  value = aws_iam_role.readonly.arn
}
