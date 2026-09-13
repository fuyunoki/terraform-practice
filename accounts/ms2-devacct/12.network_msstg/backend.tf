# NOTE: backend の設定には変数が使えない。ここだけは直書きになる。
terraform {
  backend "s3" {
    bucket         = "ms2-devacct-terraform-tfstate"
    key            = "accounts/12.network_msstg/terraform.tfstate"
    region         = "ap-northeast-1"
    dynamodb_table = "ms2-devacct-terraform-lock"
    encrypt        = true
  }
}
