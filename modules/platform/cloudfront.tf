# =============================================================================
# CloudFront
#
# NOTE: オリジンのバケットは platform_env 側の state で作られるため、
#       ここでは terraform_remote_state を増やさずに「名前で特定」している。
#       （参照を増やすと未 apply の環境が plan できなくなるため）
# =============================================================================

locals {
  assets_origin_domain = "${local.platform_prefix}-assets.s3.ap-northeast-1.amazonaws.com"

  # NOTE: CloudFront のキャッシュポリシーにホワイトリスト指定できるヘッダは 10 個まで。
  #       上限に当たったときに「入らなかったヘッダをコメントアウトで残す」のは禁止。
  #       その環境だけ壊れる。ワイルドカード化・棚卸し・上限緩和申請のどれかを選ぶこと。
  forward_headers = concat(
    [
      "User-Agent",
      "X-Service-TenantId",
      "X-Service-ClientType",
      "Authorization",
      "Origin",
    ],
    var.enable_origin_switcher ? ["X-Service-Environment"] : []
  )
}

resource "aws_cloudfront_origin_access_control" "assets" {
  name                              = "${local.name_prefix}-assets-oac"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_cache_policy" "default" {
  name        = "${local.name_prefix}-default-cache-policy"
  default_ttl = 3600
  min_ttl     = 0
  max_ttl     = 86400

  parameters_in_cache_key_and_forwarded_to_origin {
    cookies_config {
      cookie_behavior = "none"
    }

    headers_config {
      header_behavior = "whitelist"

      headers {
        items = local.forward_headers
      }
    }

    query_strings_config {
      query_string_behavior = "all"
    }

    enable_accept_encoding_gzip = true
  }
}

resource "aws_cloudfront_distribution" "main" {
  enabled = true
  comment = "${local.name_prefix} gateway"

  origin {
    origin_id                = "assets"
    domain_name              = local.assets_origin_domain
    origin_access_control_id = aws_cloudfront_origin_access_control.assets.id
  }

  origin {
    origin_id   = "alb"
    domain_name = aws_lb.main.dns_name

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "http-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  default_cache_behavior {
    target_origin_id       = "alb"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
    cached_methods         = ["GET", "HEAD"]
    cache_policy_id        = aws_cloudfront_cache_policy.default.id
  }

  ordered_cache_behavior {
    path_pattern           = "/assets/*"
    target_origin_id       = "assets"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    cache_policy_id        = aws_cloudfront_cache_policy.default.id
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }
}
