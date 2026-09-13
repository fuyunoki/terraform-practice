# =============================================================================
# accounts/ms2-prodacct の共通定義
#
# ここは「アカウントに 1 つあれば足りるリソース」を置く場所。
# VPC・ECR・GuardDuty・人が使う IAM ロールなどが該当する。
# 1 アカウントに複数環境が同居しているため、環境ごとに作ると無駄になる。
#
# 実リポジトリでは各 NN.dir/main.tf はこのファイルへの symlink。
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
      Account   = var.account_name
      Service   = var.service_name
      ManagedBy = "terraform"
    }
  }
}

data "aws_caller_identity" "current" {}

variable "account_name" {
  type    = string
  default = "ms2-prodacct"
}

variable "service_name" {
  type    = string
  default = "ms2"
}

variable "region" {
  type    = string
  default = "ap-northeast-1"
}

variable "notification_email" {
  type    = string
  default = "infra-alert@example.com"
}

locals {
  account_prefix = "${var.service_name}-${var.account_name}"
}
