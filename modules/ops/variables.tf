variable "env" {
  type = string
}

variable "service_name" {
  type = string
}

variable "kms_deletion_window_in_days" {
  type    = number
  default = 30
}

variable "enable_waf" {
  type    = bool
  default = false
}

variable "waf_allowed_ip_addresses" {
  type        = list(string)
  description = "WAF で許可する送信元 IP（空なら IP 制限しない）"
  default     = []
}

variable "log_retention_in_days" {
  type    = number
  default = 30
}
