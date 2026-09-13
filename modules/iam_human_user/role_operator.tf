# =============================================================================
# operator ロール
#   「恒常的な運用手順として定着している操作」に使う。AdminOne 経由不要。
#   新しい操作を足したくなったら、まずこのロールで賄えないかを検討する。
# =============================================================================
resource "aws_iam_role" "operator" {
  name               = "${local.name_prefix}-operator"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

data "aws_iam_policy_document" "operator" {
  # 参照系は広めに許可する（読むだけなら壊れない）
  statement {
    sid    = "ReadOnlyForOperations"
    effect = "Allow"
    actions = [
      "ecs:Describe*",
      "ecs:List*",
      "logs:GetLogEvents",
      "logs:FilterLogEvents",
      "logs:Describe*",
      "cloudwatch:GetMetricData",
      "cloudwatch:Describe*",
      "rds:Describe*",
    ]
    resources = ["*"]
  }

  # NOTE: s3:ListBucket は「バケット」に対する操作なので、末尾 /* を付けない ARN を指定する。
  dynamic "statement" {
    for_each = length(var.operator_managed_buckets) > 0 ? ["create"] : []
    content {
      sid       = "ListManagedBuckets"
      effect    = "Allow"
      actions   = ["s3:ListBucket"]
      resources = [for b in var.operator_managed_buckets : "arn:aws:s3:::${b}"]
    }
  }

  # NOTE: オブジェクト操作は「オブジェクト」に対する操作なので /* を付ける。
  #       ListBucket と同じ statement にまとめてはいけない。
  dynamic "statement" {
    for_each = length(var.operator_managed_buckets) > 0 ? ["create"] : []
    content {
      sid    = "ReadWriteManagedObjects"
      effect = "Allow"
      actions = [
        "s3:GetObject",
        "s3:PutObject",
      ]
      resources = [for b in var.operator_managed_buckets : "arn:aws:s3:::${b}/*"]
    }
  }
}

resource "aws_iam_role_policy" "operator" {
  name   = "${local.name_prefix}-operator-policy"
  role   = aws_iam_role.operator.id
  policy = data.aws_iam_policy_document.operator.json
}
