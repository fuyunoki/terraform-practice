# NOTE: backend の設定には変数が使えない（Terraform の制約）。ここだけは直書きになる。
terraform {
  backend "s3" {
    bucket         = "ms2-devacct-terraform-tfstate"
    key            = "msstg/41.db_clusters/terraform.tfstate"
    region         = "ap-northeast-1"
    dynamodb_table = "ms2-devacct-terraform-lock"
    encrypt        = true
  }
}
