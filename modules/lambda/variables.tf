# -----------------------------------------------------------------------------
# modules/lambda/variables.tf
# -----------------------------------------------------------------------------

variable "service_name" {
  description = "サービス名（リソース名のプレフィックスに使用）"
  type        = string
}

variable "function_name" {
  description = "Lambda関数のサフィックス名（例: hello, processor）"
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
  description = "Lambda関数の説明"
  type        = string
  default     = ""
}

variable "source_dir" {
  description = "ZIPパッケージ化するソースディレクトリのパス"
  type        = string
}

variable "handler" {
  description = "Lambdaハンドラ（例: handler.lambda_handler）"
  type        = string
  default     = "handler.lambda_handler"
}

variable "runtime" {
  description = "Lambdaランタイム"
  type        = string
  default     = "python3.12"
}

variable "memory_size" {
  description = "Lambda メモリサイズ (MB)"
  type        = number
  default     = 128

  validation {
    condition     = var.memory_size >= 128 && var.memory_size <= 10240
    error_message = "memory_size は 128〜10240 MB の範囲で指定してください。"
  }
}

variable "timeout" {
  description = "Lambda タイムアウト (秒)"
  type        = number
  default     = 30

  validation {
    condition     = var.timeout >= 1 && var.timeout <= 900
    error_message = "timeout は 1〜900 秒の範囲で指定してください。"
  }
}

variable "environment_variables" {
  description = "Lambda 環境変数（ENV, SERVICE_NAME は自動付与されるため不要）"
  type        = map(string)
  default     = {}
}

variable "log_retention_days" {
  description = "CloudWatch Logs の保持日数"
  type        = number
  default     = 30
}

variable "tracing_mode" {
  description = "X-Ray トレーシングモード（PassThrough / Active）"
  type        = string
  default     = "Active"

  validation {
    condition     = contains(["PassThrough", "Active"], var.tracing_mode)
    error_message = "tracing_mode は PassThrough または Active を指定してください。"
  }
}

variable "additional_policy_arns" {
  description = "IAM Role に追加でアタッチするポリシー ARN のリスト"
  type        = list(string)
  default     = []
}

variable "api_gateway_source_arn" {
  description = "API Gateway の source ARN（Lambda Permission 付与に使用）。null の場合はスキップ"
  type        = string
  default     = null
}

variable "tags" {
  description = "全リソースに付与する共通タグ"
  type        = map(string)
  default     = {}
}
