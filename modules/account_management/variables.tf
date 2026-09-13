variable "account_name" {
  type        = string
  description = "アカウント名。リソース名の構成要素としてのみ使う"
}

variable "service_name" {
  type = string
}

variable "notification_email" {
  type        = string
  description = "アラート通知先のメールアドレス"
}

variable "monthly_budget_usd" {
  type    = number
  default = 100
}

variable "budget_threshold_percent" {
  type    = number
  default = 80
}

variable "enable_guardduty_export" {
  type        = bool
  default     = false
  description = "GuardDuty の検知結果を S3 に長期保管するか"
}

variable "enable_securityhub" {
  type    = bool
  default = false
}

variable "enable_backup_vault" {
  type    = bool
  default = false
}

variable "backup_retention_days" {
  type    = number
  default = 35
}
