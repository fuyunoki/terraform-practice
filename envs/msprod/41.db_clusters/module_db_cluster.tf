module "db_cluster" {
  source = "../../../modules/db_cluster"

  env                  = var.env
  service_name         = var.service_name
  is_platform_resource = local.is_platform_resource

  subnet_ids           = data.terraform_remote_state.network.outputs.private_subnet_ids
  db_security_group_id = data.terraform_remote_state.network.outputs.db_security_group_id
  kms_key_arn          = data.terraform_remote_state.ops.outputs.kms_key_arn

  instance_class          = "db.r6g.large"
  backup_retention_period = 35

  # --- フラグ ---
  reader_instance_count      = local.querydb_feature_flg.enable_reader_instance ? 1 : 0
  enable_slow_query_log      = local.querydb_feature_flg.enable_slow_query_log
  enable_deletion_protection = !local.development_mode_flg.disable_deletion_protection

  parameter_store_prefix = var.parameter_store_prefix
}
