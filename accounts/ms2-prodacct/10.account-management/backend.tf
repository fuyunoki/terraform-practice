# NOTE: backend の設定には変数が使えない。ここだけは直書きになる。
terraform {
  backend "s3" {
    bucket         = "ms2-prodacct-terraform-tfstate"
    key            = "accounts/10.account-management/terraform.tfstate"
    region         = "ap-northeast-1"
    dynamodb_table = "ms2-prodacct-terraform-lock"
    encrypt        = true
  }
}
