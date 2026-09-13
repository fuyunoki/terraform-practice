variable "account_name" {
  type = string
}

variable "service_name" {
  type = string
}

variable "trusted_account_id" {
  type        = string
  description = "このアカウントのロールを Assume できる元アカウント（踏み台アカウント）の ID"
}

variable "require_mfa" {
  type    = bool
  default = true
}

variable "operator_managed_buckets" {
  type        = list(string)
  description = "operator ロールが読み書きしてよい S3 バケット名"
  default     = []
}

variable "enable_infra_admin" {
  type        = bool
  default     = false
  description = "一時的・例外的な操作に使う強い権限ロールを作るか"
}
