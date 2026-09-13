# =============================================================================
# アカウント共通リソース（ECR / SSM / SES）
#
# 同じアカウントに同居する全環境がここのリポジトリ・パラメータを共有する。
# 環境ごとに作らないのは「アカウントに 1 つあれば足りる」ため。
# =============================================================================

module "account_global_resources" {
  source = "../../../modules/account_global_resources"

  account_name = var.account_name
  service_name = var.service_name

  ecr_repositories = [
    "backend",
    "batch",
    "migration",
  ]
  ecr_image_retention_count = 30

  ssm_parameter_prefix = "/${var.service_name}/${var.account_name}"

  enable_ses_domain = true
  ses_domain        = "sb.example.com"
}
