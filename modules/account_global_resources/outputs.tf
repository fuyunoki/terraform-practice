output "ecr_repository_urls" {
  value = { for k, v in aws_ecr_repository.main : k => v.repository_url }
}

output "ssm_parameter_prefix" {
  value = var.ssm_parameter_prefix
}
