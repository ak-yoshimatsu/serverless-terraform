# -----------------------------------------------------------------------------
# environments/dev/outputs.tf
# -----------------------------------------------------------------------------

# ── API Gateway ──────────────────────────────────────────────────────────────

output "api_endpoint" {
  description = "API エンドポイント URL"
  value       = module.api_gateway.api_endpoint
}

output "api_url_hello" {
  description = "GET /hello エンドポイント URL"
  value       = "${module.api_gateway.api_endpoint}/hello"
}

output "api_url_get_user" {
  description = "GET /users/{id} エンドポイント URL（{id} を置き換えて使用）"
  value       = "${module.api_gateway.api_endpoint}/users/{id}"
}

output "api_execution_arn" {
  description = "API 実行 ARN（Lambda Permission に使用）"
  value       = module.api_gateway.execution_arn
}

output "api_access_log_group" {
  description = "API Gateway アクセスログ CloudWatch Log Group"
  value       = module.api_gateway.access_log_group_name
}

# ── Lambda: hello ─────────────────────────────────────────────────────────────

output "lambda_hello_function_name" {
  description = "Lambda 関数名 (hello)"
  value       = module.lambda_hello.function_name
}

output "lambda_hello_log_group" {
  description = "Lambda (hello) CloudWatch Log Group"
  value       = module.lambda_hello.log_group_name
}

# ── Lambda: users ─────────────────────────────────────────────────────────────

output "lambda_users_function_name" {
  description = "Lambda 関数名 (users)"
  value       = module.lambda_users.function_name
}

output "lambda_users_log_group" {
  description = "Lambda (users) CloudWatch Log Group"
  value       = module.lambda_users.log_group_name
}
