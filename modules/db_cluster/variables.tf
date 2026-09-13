variable "env" {
  type = string
}

variable "service_name" {
  type = string
}

variable "is_platform_resource" {
  type        = bool
  description = "false の環境は DB を作らず、platform_env の DB を共有して使う"
}

variable "subnet_ids" {
  type = list(string)
}

variable "db_security_group_id" {
  type = string
}

variable "kms_key_arn" {
  type = string
}

variable "engine_version" {
  type    = string
  default = "8.0.mysql_aurora.3.05.2"
}

variable "instance_class" {
  type    = string
  default = "db.t4g.medium"
}

variable "reader_instance_count" {
  type        = number
  default     = 0
  description = "リーダーインスタンスの台数。開発環境は 0（ライターのみ）"
}

variable "backup_retention_period" {
  type    = number
  default = 7
}

variable "enable_deletion_protection" {
  type    = bool
  default = true
}

variable "enable_slow_query_log" {
  type    = bool
  default = false
}

variable "parameter_store_prefix" {
  type = string
}
