# -----------------------------------------------------------------------------
# modules/api_gateway/variables.tf
# -----------------------------------------------------------------------------

variable "service_name" {
  description = "サービス名（リソース名のプレフィックスに使用）"
  type        = string
}

variable "env" {
  description = "デプロイ環境（dev / stg / prod）"
  type        = string

  validation {
    condition     = contains(["dev", "stg", "prod"], var.env)
    error_message = "env は dev / stg / prod のいずれかを指定してください。"
  }
}

variable "description" {
  description = "API Gateway の説明"
  type        = string
  default     = ""
}

# -----------------------------------------------------------------------------
# ルート定義
# -----------------------------------------------------------------------------

variable "routes" {
  description = <<-EOT
    ルートの定義マップ。キーは任意の識別子。

    例:
    routes = {
      hello = {
        route_key         = "GET /hello"
        lambda_invoke_arn = module.lambda_hello.invoke_arn
        auth_required     = false
      }
      get_user = {
        route_key         = "GET /users/{id}"
        lambda_invoke_arn = module.lambda_users.invoke_arn
        auth_required     = true
      }
    }
  EOT

  type = map(object({
    route_key         = string
    lambda_invoke_arn = string
    auth_required     = optional(bool, false)
  }))
}

# -----------------------------------------------------------------------------
# JWT Authorizer
# -----------------------------------------------------------------------------

variable "jwt_authorizer" {
  description = <<-EOT
    JWT Authorizer の設定。enabled = false のときは作成しない。

    Cognito の場合:
      issuer   = "https://cognito-idp.{region}.amazonaws.com/{user_pool_id}"
      audience = ["{app_client_id}"]
  EOT

  type = object({
    enabled  = bool
    issuer   = optional(string, "")
    audience = optional(list(string), [])
  })

  default = {
    enabled  = false
    issuer   = ""
    audience = []
  }
}

# -----------------------------------------------------------------------------
# スロットリング
# -----------------------------------------------------------------------------

variable "throttling_burst_limit" {
  description = "バーストスロットリング上限（リクエスト数）"
  type        = number
  default     = 100
}

variable "throttling_rate_limit" {
  description = "レートスロットリング上限（リクエスト/秒）"
  type        = number
  default     = 50
}

# -----------------------------------------------------------------------------
# CORS
# -----------------------------------------------------------------------------

variable "cors_allow_origins" {
  description = "CORS 許可オリジン"
  type        = list(string)
  default     = ["*"]
}

variable "cors_allow_methods" {
  description = "CORS 許可メソッド"
  type        = list(string)
  default     = ["GET", "POST", "PUT", "DELETE", "OPTIONS"]
}

variable "cors_allow_headers" {
  description = "CORS 許可ヘッダ"
  type        = list(string)
  default     = ["Content-Type", "Authorization", "X-Api-Key"]
}

# -----------------------------------------------------------------------------
# ログ・タグ
# -----------------------------------------------------------------------------

variable "log_retention_days" {
  description = "アクセスログの保持日数"
  type        = number
  default     = 30
}

variable "tags" {
  description = "全リソースに付与する共通タグ"
  type        = map(string)
  default     = {}
}
