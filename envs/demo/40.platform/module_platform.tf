# =============================================================================
# envs 側の責務
#   - どの環境で何を有効にするか（フラグの解決）
#   - 環境ごとのサイズ・値の指定
# モジュールには「解決済みの bool と値」だけを渡す。
# =============================================================================

module "platform" {
  source = "../../../modules/platform"

  env                  = var.env
  service_name         = var.service_name
  platform_env         = var.platform_env
  is_platform_resource = local.is_platform_resource

  vpc_id                = data.terraform_remote_state.network.outputs.vpc
  public_subnet_ids     = data.terraform_remote_state.network.outputs.public_subnet_ids
  private_subnet_ids    = data.terraform_remote_state.network.outputs.private_subnet_ids
  alb_security_group_id = data.terraform_remote_state.network.outputs.alb_security_group_id
  app_security_group_id = data.terraform_remote_state.network.outputs.app_security_group_id

  kms_key_arn                 = data.terraform_remote_state.ops.outputs.kms_key_arn
  log_group_name              = data.terraform_remote_state.ops.outputs.app_log_group_name
  ecs_task_execution_role_arn = data.terraform_remote_state.ops.outputs.ecs_task_execution_role_arn
  ecs_task_role_arn           = data.terraform_remote_state.ops.outputs.ecs_task_role_arn

  parameter_store_prefix = var.parameter_store_prefix

  # --- サイズ（環境ごとの値） ---
  backend_desired_count    = 2
  backend_cpu              = 1024
  backend_memory           = 2048
  autoscaling_min_capacity = 2
  autoscaling_max_capacity = 10

  # --- フラグ（global_variables で解決した結果を渡す） ---
  enable_sandbox_bucket     = local.feature_flg.enable_sandbox_bucket
  enable_operator_cp_access = local.feature_flg.enable_operator_cp_access
  operator_role_arns        = local.feature_flg.enable_operator_cp_access ? [local.operator_role_arn] : []
  enable_ttl                = local.feature_flg.enable_ttl
  enable_origin_switcher    = local.feature_flg.enable_origin_switcher
  enable_audit_log_archive  = local.feature_flg.enable_audit_log_archive
  enable_ecs_exec           = local.development_mode_flg.enable_ecs_exec
}
