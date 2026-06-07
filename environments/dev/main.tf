# -----------------------------------------------------------------------------
# environments/dev/main.tf
# -----------------------------------------------------------------------------

locals {
  env          = "dev"
  service_name = "serverless-app"
  aws_region   = "ap-northeast-1"

  common_tags = {
    Env       = local.env
    Service   = local.service_name
    ManagedBy = "terraform"
  }
}

# -----------------------------------------------------------------------------
# Lambda: hello  (GET /hello?name=xxx)
# -----------------------------------------------------------------------------

module "lambda_hello" {
  source = "../../modules/lambda"

  service_name  = local.service_name
  function_name = "hello"
  env           = local.env
  description   = "Hello エンドポイント (GET /hello)"

  source_dir = "${path.root}/../../src/hello"
  handler    = "handler.lambda_handler"
  runtime    = "python3.12"

  memory_size = 128
  timeout     = 30

  environment_variables = {
    LOG_LEVEL = "INFO"
  }

  log_retention_days = 7
  tracing_mode       = "Active"

  # API Gateway からの呼び出しを許可
  api_gateway_source_arn = "${module.api_gateway.execution_arn}/*/*"

  tags = local.common_tags
}

# -----------------------------------------------------------------------------
# Lambda: users  (GET /users/{id})
# -----------------------------------------------------------------------------

module "lambda_users" {
  source = "../../modules/lambda"

  service_name  = local.service_name
  function_name = "users"
  env           = local.env
  description   = "Users エンドポイント (GET /users/{id})"

  source_dir = "${path.root}/../../src/users"
  handler    = "handler.lambda_handler"
  runtime    = "python3.12"

  memory_size = 128
  timeout     = 30

  environment_variables = {
    LOG_LEVEL = "INFO"
  }

  log_retention_days = 7
  tracing_mode       = "Active"

  # API Gateway からの呼び出しを許可
  api_gateway_source_arn = "${module.api_gateway.execution_arn}/*/*"

  tags = local.common_tags
}

# -----------------------------------------------------------------------------
# API Gateway: HTTP API (v2)
# -----------------------------------------------------------------------------

module "api_gateway" {
  source = "../../modules/api_gateway"

  service_name = local.service_name
  env          = local.env
  description  = "Serverless App HTTP API (dev)"

  routes = {
    hello = {
      route_key         = "GET /hello"
      lambda_invoke_arn = module.lambda_hello.invoke_arn
      auth_required     = false  # /hello は認証不要
    }
    get_user = {
      route_key         = "GET /users/{id}"
      lambda_invoke_arn = module.lambda_users.invoke_arn
      auth_required     = false  # JWT有効化時は true に変更
    }
  }

  # JWT Authorizer（現在は無効。Cognito 準備後に enabled = true にする）
  jwt_authorizer = {
    enabled  = false
    issuer   = ""  # "https://cognito-idp.ap-northeast-1.amazonaws.com/<UserPoolId>"
    audience = []  # ["<AppClientId>"]
  }

  throttling_burst_limit = 100
  throttling_rate_limit  = 50

  cors_allow_origins = ["*"]  # prod では具体的なオリジンに絞る
  log_retention_days = 7

  tags = local.common_tags
}
