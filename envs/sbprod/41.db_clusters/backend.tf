# NOTE: backend の設定には変数が使えない（Terraform の制約）。ここだけは直書きになる。
terraform {
  backend "s3" {
    bucket         = "sb-prodacct-terraform-tfstate"
    key            = "sbprod/41.db_clusters/terraform.tfstate"
    region         = "ap-northeast-1"
    dynamodb_table = "sb-prodacct-terraform-lock"
    encrypt        = true
  }
}
