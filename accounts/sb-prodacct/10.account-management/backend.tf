# NOTE: backend の設定には変数が使えない。ここだけは直書きになる。
terraform {
  backend "s3" {
    bucket         = "sb-prodacct-terraform-tfstate"
    key            = "accounts/10.account-management/terraform.tfstate"
    region         = "ap-northeast-1"
    dynamodb_table = "sb-prodacct-terraform-lock"
    encrypt        = true
  }
}
