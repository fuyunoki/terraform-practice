# =============================================================================
# envs/xlprod1 の共通定義
#
# 実リポジトリでは envs/xlprod1/<NN.dir>/main.tf はこのファイルへの symlink。
# この練習リポジトリでは Windows の都合で実体コピーを配っている。
#   編集するのはこのファイルだけ。配布は tools/sync-shared.sh が行う。
# =============================================================================

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Env       = var.env
      Service   = var.service_name
      ManagedBy = "terraform"
    }
  }
}

data "aws_caller_identity" "current" {}

variable "env" {
  type    = string
  default = "xlprod1"
}

variable "service_name" {
  type    = string
  default = "ms2"
}

variable "account_name" {
  type    = string
  default = "ms2-prodacct"
}

variable "region" {
  type    = string
  default = "ap-northeast-1"
}

# NOTE: 実体リソース（S3/RDS など）を持つ環境の名前。
#       自分自身と同じなら「持つ側」、違うなら「借りる側」。
variable "platform_env" {
  type    = string
  default = "msprod"
}

variable "parameter_store_prefix" {
  type    = string
  default = "/ms2/xlprod1"
}

locals {
  # このディレクトリが実体リソースを作るかどうかの唯一の判定
  is_platform_resource = var.env == var.platform_env

  # xl 系（借りる側）かどうか。ドメイン名の切り替えなどに使う
  is_xlenv = var.env != var.platform_env

  name_prefix     = "${var.service_name}-${var.env}"
  platform_prefix = "${var.service_name}-${var.platform_env}"

  # NOTE: outputs 依存を増やさないため、他 state のロールは ARN を名前で組み立てる
  operator_role_arn = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${var.service_name}-${var.account_name}-operator"
}
