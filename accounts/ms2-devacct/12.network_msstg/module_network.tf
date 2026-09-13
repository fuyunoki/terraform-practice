# =============================================================================
# msstg 用の VPC
#
# 「環境のリソース」だが、VPC はアカウント側で管理する（envs/ を探しても無い）。
# 同じアカウントに同居する他環境と CIDR が重ならないようにすること。
# =============================================================================

module "network" {
  source = "../../../modules/network"

  env          = "msstg"
  service_name = var.service_name

  vpc_cidr = "10.2.0.0/16"
  azs      = ["ap-northeast-1a", "ap-northeast-1c"]

  enable_nat_gateway = false
  single_nat_gateway = true
  enable_flow_log    = false
}
