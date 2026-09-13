variable "env" {
  type = string
}

variable "service_name" {
  type = string
}

variable "kms_key_arn" {
  type = string
}

variable "log_retention_in_days" {
  type    = number
  default = 30
}

variable "batch_schedule_expression" {
  type    = string
  default = "cron(0 18 * * ? *)"
}

variable "enable_batch" {
  type    = bool
  default = false
}

variable "target_bucket_name" {
  type        = string
  description = "バッチが読み書きするバケット名（platform_env 側のバケット）"
}

variable "enable_debug_log" {
  type    = bool
  default = false
}
