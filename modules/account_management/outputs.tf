output "alert_topic_arn" {
  value = aws_sns_topic.alert.arn
}

output "guardduty_detector_id" {
  value = aws_guardduty_detector.main.id
}
