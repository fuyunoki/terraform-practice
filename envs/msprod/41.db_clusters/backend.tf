# NOTE: backend の設定には変数が使えない（Terraform の制約）。ここだけは直書きになる。
terraform {
  backend "s3" {
    bucket         = "ms2-prodacct-terraform-tfstate"
    key            = "msprod/41.db_clusters/terraform.tfstate"
    region         = "ap-northeast-1"
    dynamodb_table = "ms2-prodacct-terraform-lock"
    encrypt        = true
  }
}
