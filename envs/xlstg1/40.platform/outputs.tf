output "cloudfront_domain_name" {
  value = module.platform.cloudfront_domain_name
}

output "ecs_cluster_name" {
  value = module.platform.ecs_cluster_name
}

output "assets_bucket_name" {
  value = module.platform.assets_bucket_name
}
