# NOTE: backend の設定には変数が使えない。ここだけは直書きになる。
terraform {
  backend "s3" {
    bucket         = "ms2-prodacct-terraform-tfstate"
    key            = "accounts/20.account-global-resources/terraform.tfstate"
    region         = "ap-northeast-1"
    dynamodb_table = "ms2-prodacct-terraform-lock"
    encrypt        = true
  }
}
