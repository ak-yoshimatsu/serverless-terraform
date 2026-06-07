# -----------------------------------------------------------------------------
# modules/api_gateway/outputs.tf
# -----------------------------------------------------------------------------

output "api_id" {
  description = "HTTP API の ID"
  value       = aws_apigatewayv2_api.this.id
}

output "api_endpoint" {
  description = "API エンドポイント URL（末尾スラッシュなし）"
  value       = aws_apigatewayv2_api.this.api_endpoint
}

output "execution_arn" {
  description = "実行 ARN（Lambda Permission の source_arn に使用: {execution_arn}/*/*）"
  value       = aws_apigatewayv2_api.this.execution_arn
}

output "stage_id" {
  description = "$default ステージ ID"
  value       = aws_apigatewayv2_stage.default.id
}

output "access_log_group_name" {
  description = "アクセスログの CloudWatch Log Group 名"
  value       = aws_cloudwatch_log_group.access_log.name
}

output "jwt_authorizer_id" {
  description = "JWT Authorizer の ID（enabled = false のときは null）"
  value       = var.jwt_authorizer.enabled ? aws_apigatewayv2_authorizer.jwt[0].id : null
}
