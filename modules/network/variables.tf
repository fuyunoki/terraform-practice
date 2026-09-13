variable "env" {
  type        = string
  description = "この VPC を使う環境名。リソース名の構成要素としてのみ使う（環境判定には使わない）"
}

variable "service_name" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "azs" {
  type        = list(string)
  description = "サブネットを配置する AZ"
}

variable "enable_nat_gateway" {
  type        = bool
  default     = false
  description = "NAT Gateway を作るか。default は false（最小権限・無効が原則）"
}

variable "single_nat_gateway" {
  type        = bool
  default     = true
  description = "true なら NAT を 1 台だけ作って全 AZ で共有する（コスト削減）"
}

variable "enable_flow_log" {
  type    = bool
  default = false
}

variable "flow_log_retention_in_days" {
  type    = number
  default = 30
}
