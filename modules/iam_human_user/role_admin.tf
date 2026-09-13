# =============================================================================
# infra-admin ロール
#   一時的・例外的な操作用。AdminOne 経由での利用を前提にする。
#   default = false にしてあるのは「必要なアカウントだけが明示的に有効化する」ため。
# =============================================================================
resource "aws_iam_role" "infra_admin" {
  count = var.enable_infra_admin ? 1 : 0

  name                 = "${local.name_prefix}-infra-admin"
  assume_role_policy   = data.aws_iam_policy_document.assume_role.json
  max_session_duration = 3600
}

resource "aws_iam_role_policy_attachment" "infra_admin" {
  count = var.enable_infra_admin ? 1 : 0

  role       = aws_iam_role.infra_admin[0].name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# 誰でも入れる読み取り専用ロール
resource "aws_iam_role" "readonly" {
  name               = "${local.name_prefix}-readonly"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

resource "aws_iam_role_policy_attachment" "readonly" {
  role       = aws_iam_role.readonly.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}
