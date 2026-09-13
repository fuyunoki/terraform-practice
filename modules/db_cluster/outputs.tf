output "cluster_endpoint" {
  value = local.create_db ? aws_rds_cluster.main[0].endpoint : null
}

output "cluster_reader_endpoint" {
  value = local.create_db ? aws_rds_cluster.main[0].reader_endpoint : null
}

output "cluster_identifier" {
  value = local.create_db ? aws_rds_cluster.main[0].cluster_identifier : null
}
