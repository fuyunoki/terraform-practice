output "batch_function_name" {
  value = local.create ? aws_lambda_function.batch[0].function_name : null
}
