# ============================================================
# この PR での変更部分の抜粋（レビュー対象。わざと間違えてあります）
# ============================================================

resource "aws_cloudwatch_event_rule" "alarm_to_slack" {
  name = "${local.name_prefix}-alarm-to-slack"

  event_pattern = jsonencode({
    source      = ["aws.cloudwatch"]
    detail-type = ["CloudWatch Alarm State Change"]
    detail = {
      alarmName = [
        {
          anything-but = [
            { suffix = "-CPUUsage" },
            { suffix = "-MemoryUsage" },
            { suffix = "-ErrorRate" },
            { suffix = "-DatabaseConnections" },
            { suffix = "-ecsite-QueueDepth" },
            { suffix = "-querydb-SlowQuery" },
          ]
        }
      ]
    }
  })
}
