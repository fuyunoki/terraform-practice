locals {
  name_prefix = "${var.service_name}-${var.env}"
  create      = var.enable_batch
}

data "aws_iam_policy_document" "lambda_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "batch" {
  count = local.create ? 1 : 0

  name               = "${local.name_prefix}-batch-lambda"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json
}

data "aws_iam_policy_document" "batch" {
  count = local.create ? 1 : 0

  statement {
    sid    = "WriteLogs"
    effect = "Allow"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]
    resources = ["${aws_cloudwatch_log_group.batch[0].arn}:*"]
  }

  # NOTE: ListBucket はバケット ARN（末尾 /* なし）に対して許可する。
  statement {
    sid       = "ListTargetBucket"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::${var.target_bucket_name}"]
  }

  # NOTE: オブジェクト操作は /* 付きの ARN。削除要件がないので DeleteObject は入れない。
  statement {
    sid    = "ReadWriteTargetObjects"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
    ]
    resources = ["arn:aws:s3:::${var.target_bucket_name}/*"]
  }

  statement {
    sid    = "DecryptWithCommonKey"
    effect = "Allow"
    actions = [
      "kms:Decrypt",
      "kms:GenerateDataKey",
    ]
    resources = [var.kms_key_arn]
  }
}

resource "aws_iam_role_policy" "batch" {
  count = local.create ? 1 : 0

  name   = "${local.name_prefix}-batch-lambda-policy"
  role   = aws_iam_role.batch[0].id
  policy = data.aws_iam_policy_document.batch[0].json
}

resource "aws_cloudwatch_log_group" "batch" {
  count = local.create ? 1 : 0

  name              = "/aws/lambda/${local.name_prefix}-batch"
  retention_in_days = var.log_retention_in_days
}

resource "aws_lambda_function" "batch" {
  count = local.create ? 1 : 0

  function_name = "${local.name_prefix}-batch"
  role          = aws_iam_role.batch[0].arn
  runtime       = "python3.12"
  handler       = "main.handler"
  filename      = "${path.module}/dummy/batch.zip"
  timeout       = 300

  environment {
    variables = {
      TARGET_BUCKET = var.target_bucket_name
      LOG_LEVEL     = var.enable_debug_log ? "DEBUG" : "INFO"
    }
  }

  # NOTE: デプロイはアプリ側パイプラインが行うため、コードのハッシュは Terraform で見ない。
  lifecycle {
    ignore_changes = [
      filename,
      source_code_hash,
      environment,
    ]
  }
}

resource "aws_cloudwatch_event_rule" "batch" {
  count = local.create ? 1 : 0

  name                = "${local.name_prefix}-batch-schedule"
  schedule_expression = var.batch_schedule_expression
}

resource "aws_cloudwatch_event_target" "batch" {
  count = local.create ? 1 : 0

  rule = aws_cloudwatch_event_rule.batch[0].name
  arn  = aws_lambda_function.batch[0].arn
}

resource "aws_lambda_permission" "batch" {
  count = local.create ? 1 : 0

  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.batch[0].function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.batch[0].arn
}
