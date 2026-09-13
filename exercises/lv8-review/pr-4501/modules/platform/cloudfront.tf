# ============================================================
# この PR での変更部分の抜粋（レビュー対象。わざと間違えてあります）
# ============================================================

locals {
  forward_headers = concat(
    [
      "User-Agent",
      "X-Service-TenantId",
      "X-Service-ClientType",
      "Authorization",
      "Origin",
      "Accept-Language",
      "Referer",
      "X-Service-ExportId",
      "X-Service-ExportFormat",
      # "X-Service-ExportRange",     # 10個制限で入らなかったので一旦コメントアウト
      # "X-Service-ExportEncoding",  # 同上
    ],
    var.enable_origin_switcher ? ["X-Service-Environment"] : []
  )
}

# ↓ リソース名を分かりやすく変更しました
resource "aws_cloudfront_cache_policy" "gateway_default" {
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
