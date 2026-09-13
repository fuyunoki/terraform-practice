# 番号の小さいディレクトリ（＝先に apply されるもの）の outputs を読む。
# 逆向き（小さい番号から大きい番号への参照）はしてはいけない。
data "terraform_remote_state" "network" {
  backend = "s3"

  config = {
    bucket = "ms2-prodacct-terraform-tfstate"
    key    = "accounts/11.network_xlprod1/terraform.tfstate"
    region = "ap-northeast-1"
  }
}

# NOTE: 30.ops を持たない環境（xl 系）は platform_env 側の 30.ops を借りて参照する。
data "terraform_remote_state" "ops" {
  backend = "s3"

  config = {
    bucket = "ms2-prodacct-terraform-tfstate"
    key    = "msprod/30.ops/terraform.tfstate"
    region = "ap-northeast-1"
  }
}
