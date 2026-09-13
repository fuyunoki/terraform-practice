variable "account_name" {
  type = string
}

variable "service_name" {
  type = string
}

variable "ecr_repositories" {
  type        = list(string)
  description = "このアカウントで共有する ECR リポジトリ名の一覧"
  default     = []
}

variable "ecr_image_retention_count" {
  type    = number
  default = 30
}

variable "ssm_parameter_prefix" {
  type        = string
  description = "SSM パラメータのプレフィックス（例: /ms2/ms2-devacct）"
}

variable "enable_ses_domain" {
  type    = bool
  default = false
}

variable "ses_domain" {
  type    = string
  default = ""
}
