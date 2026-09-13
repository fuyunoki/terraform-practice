# =============================================================================
# modules/platform の入力
#
# ルール: ここに環境名（"msdev" など）を書かない。
#   「どの環境で有効にするか」の判断は envs/ 側の責務で、
#   モジュールは bool / 値だけを受け取る。
# =============================================================================

variable "env" {
  type        = string
  description = "リソース名の構成要素としてのみ使う"
}

variable "service_name" {
  type = string
}

variable "platform_env" {
  type        = string
  description = "実体リソース（S3/DB など）を持つ環境名。リソース名の構成要素としてのみ使う"
}

variable "is_platform_resource" {
  type        = bool
  description = "true なら実体リソースを自分で作る。false なら platform_env のものを借りる"
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "alb_security_group_id" {
  type = string
}

variable "app_security_group_id" {
  type = string
}

variable "kms_key_arn" {
  type = string
}

variable "log_group_name" {
  type = string
}

variable "ecs_task_execution_role_arn" {
  type = string
}

variable "ecs_task_role_arn" {
  type = string
}

variable "ecr_image_url" {
  type    = string
  default = "public.ecr.aws/nginx/nginx:latest"
}

# --- 台数・サイズ -------------------------------------------------------------

variable "backend_desired_count" {
  type    = number
  default = 1
}

variable "backend_cpu" {
  type    = number
  default = 256
}

variable "backend_memory" {
  type    = number
  default = 512
}

variable "autoscaling_min_capacity" {
  type    = number
  default = 1
}

variable "autoscaling_max_capacity" {
  type    = number
  default = 2
}

# --- フラグ（すべて最小権限・無効が default） ---------------------------------

variable "enable_sandbox_bucket" {
  type        = bool
  default     = false
  description = "テナント検証用 S3 バケットを作るか"
}

variable "enable_operator_cp_access" {
  type        = bool
  default     = false
  description = "sandbox バケットに operator ロールからのアクセスを許可するか"
}

variable "operator_role_arns" {
  type        = list(string)
  default     = []
  description = "enable_operator_cp_access = true のときに許可する IAM ロール ARN"
}

variable "enable_ttl" {
  type        = bool
  default     = false
  description = "sandbox バケットのオブジェクトを一定期間で自動削除するか"
}

variable "ttl_days" {
  type    = number
  default = 7
}

variable "enable_ecs_exec" {
  type        = bool
  default     = false
  description = "ECS Exec（コンテナへのログイン）を許可するか。本番では false のまま"
}

variable "enable_origin_switcher" {
  type        = bool
  default     = false
  description = "CloudFront で新旧オリジンを切り替える仕組みを有効にするか"
}

variable "enable_audit_log_archive" {
  type    = bool
  default = false
}

variable "audit_log_retention_days" {
  type    = number
  default = 365
}

variable "parameter_store_prefix" {
  type = string
}
