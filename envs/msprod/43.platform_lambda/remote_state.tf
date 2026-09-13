
# NOTE: 30.ops を持たない環境（xl 系）は platform_env 側の 30.ops を借りて参照する。
data "terraform_remote_state" "ops" {
  backend = "s3"

  config = {
    bucket = "ms2-prodacct-terraform-tfstate"
    key    = "msprod/30.ops/terraform.tfstate"
    region = "ap-northeast-1"
  }
}
