# -----------------------------------------------------------------------------
# modules/api_gateway/main.tf
# API Gateway HTTP API (v2) + Routes + Integrations + JWT Authorizer (optional)
# -----------------------------------------------------------------------------

locals {
  api_name = "${var.service_name}-${var.env}"
}

# -----------------------------------------------------------------------------
# HTTP API
# -----------------------------------------------------------------------------

resource "aws_apigatewayv2_api" "this" {
  name          = local.api_name
  protocol_type = "HTTP"
  description   = var.description

  cors_configuration {
    allow_headers = var.cors_allow_headers
    allow_methods = var.cors_allow_methods
    allow_origins = var.cors_allow_origins
    max_age       = 300
  }

  tags = var.tags
}

# -----------------------------------------------------------------------------
# Stage（$default = ステージレスURL）
# -----------------------------------------------------------------------------

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.this.id
  name        = "$default"
  auto_deploy = true

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.access_log.arn
    format = jsonencode({
      requestId        = "$context.requestId"
      sourceIp         = "$context.identity.sourceIp"
      httpMethod       = "$context.httpMethod"
      routeKey         = "$context.routeKey"
      path             = "$context.path"
      status           = "$context.status"
      responseLength   = "$context.responseLength"
      durationMs       = "$context.responseLatency"
      userAgent        = "$context.identity.userAgent"
      integrationError = "$context.integrationErrorMessage"
    })
  }

  default_route_settings {
    throttling_burst_limit = var.throttling_burst_limit
    throttling_rate_limit  = var.throttling_rate_limit
  }

  tags = var.tags
}

# -----------------------------------------------------------------------------
# CloudWatch Logs（アクセスログ）
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_log_group" "access_log" {
  name              = "/aws/apigateway/${local.api_name}"
  retention_in_days = var.log_retention_days

  tags = var.tags
}

# -----------------------------------------------------------------------------
# JWT Authorizer（enabled = true のときのみ作成）
# -----------------------------------------------------------------------------

resource "aws_apigatewayv2_authorizer" "jwt" {
  count = var.jwt_authorizer.enabled ? 1 : 0

  api_id           = aws_apigatewayv2_api.this.id
  authorizer_type  = "JWT"
  identity_sources = ["$request.header.Authorization"]
  name             = "${local.api_name}-jwt-authorizer"

  jwt_configuration {
    audience = var.jwt_authorizer.audience
    issuer   = var.jwt_authorizer.issuer
  }
}

locals {
  authorizer_id = var.jwt_authorizer.enabled ? aws_apigatewayv2_authorizer.jwt[0].id : null
}

# -----------------------------------------------------------------------------
# Lambda Integration + Route（ルートごとにループ）
# -----------------------------------------------------------------------------

resource "aws_apigatewayv2_integration" "lambda" {
  for_each = var.routes

  api_id             = aws_apigatewayv2_api.this.id
  integration_type   = "AWS_PROXY"
  integration_uri    = each.value.lambda_invoke_arn
  payload_format_version = "2.0"  # HTTP API の推奨フォーマット
}

resource "aws_apigatewayv2_route" "this" {
  for_each = var.routes

  api_id    = aws_apigatewayv2_api.this.id
  route_key = each.value.route_key  # 例: "GET /hello" "GET /users/{id}"

  target = "integrations/${aws_apigatewayv2_integration.lambda[each.key].id}"

  # JWT認証が有効 かつ ルートに auth_required = true の場合のみ適用
  authorization_type = (
    var.jwt_authorizer.enabled && try(each.value.auth_required, false)
    ? "JWT"
    : "NONE"
  )
  authorizer_id = (
    var.jwt_authorizer.enabled && try(each.value.auth_required, false)
    ? local.authorizer_id
    : null
  )
}
