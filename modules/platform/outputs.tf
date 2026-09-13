output "cloudfront_domain_name" {
  value = aws_cloudfront_distribution.main.domain_name
}

output "alb_dns_name" {
  value = aws_lb.main.dns_name
}

output "ecs_cluster_name" {
  value = aws_ecs_cluster.main.name
}

output "ecs_service_name" {
  value = aws_ecs_service.backend.name
}

output "assets_bucket_name" {
  value = var.is_platform_resource ? aws_s3_bucket.assets[0].bucket : null
}

output "sandbox_bucket_name" {
  value = local.create_sandbox_bucket ? aws_s3_bucket.tenant_sandbox[0].bucket : null
}
