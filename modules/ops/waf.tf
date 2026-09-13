resource "aws_wafv2_ip_set" "allowed" {
  count = var.enable_waf && length(var.waf_allowed_ip_addresses) > 0 ? 1 : 0

  name               = "${local.name_prefix}-allowed-ip"
  scope              = "CLOUDFRONT"
  ip_address_version = "IPV4"
  addresses          = var.waf_allowed_ip_addresses
}

resource "aws_wafv2_web_acl" "main" {
  count = var.enable_waf ? 1 : 0

  name  = "${local.name_prefix}-web-acl"
  scope = "CLOUDFRONT"

  default_action {
    allow {}
  }

  # AWS マネージドルール（共通の攻撃パターン）
  rule {
    name     = "AWSManagedRulesCommonRuleSet"
    priority = 1

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${local.name_prefix}-common"
      sampled_requests_enabled   = true
    }
  }

  # NOTE: IP 制限は「検証環境を社内からだけ見せたい」ときにだけ使う。
  #       許可 IP が空のときはルールごと作らない（＝制限なし）。
  dynamic "rule" {
    for_each = length(var.waf_allowed_ip_addresses) > 0 ? ["create"] : []
    content {
      name     = "AllowOnlyListedIp"
      priority = 10

      action {
        block {}
      }

      statement {
        not_statement {
          statement {
            ip_set_reference_statement {
              arn = aws_wafv2_ip_set.allowed[0].arn
            }
          }
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${local.name_prefix}-ip-block"
        sampled_requests_enabled   = true
      }
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "${local.name_prefix}-web-acl"
    sampled_requests_enabled   = true
  }
}
