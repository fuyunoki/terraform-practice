locals {
  name_prefix = "${var.service_name}-${var.account_name}"
}

# 人が使うロールはすべて、踏み台アカウントからの AssumeRole でしか入れない。
data "aws_iam_policy_document" "assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${var.trusted_account_id}:root"]
    }

    dynamic "condition" {
      for_each = var.require_mfa ? ["create"] : []
      content {
        test     = "Bool"
        variable = "aws:MultiFactorAuthPresent"
        values   = ["true"]
      }
    }
  }
}
