# -----------------------------------------------------------------------------
# modules/lambda/outputs.tf
# -----------------------------------------------------------------------------

output "function_name" {
  description = "Lambda 関数名"
  value       = aws_lambda_function.this.function_name
}

output "function_arn" {
  description = "Lambda 関数 ARN"
  value       = aws_lambda_function.this.arn
}

output "invoke_arn" {
  description = "Lambda 呼び出し ARN（API Gateway の integration_uri に使用）"
  value       = aws_lambda_function.this.invoke_arn
}

output "role_arn" {
  description = "Lambda 実行 IAM Role の ARN"
  value       = aws_iam_role.this.arn
}

output "role_name" {
  description = "Lambda 実行 IAM Role 名"
  value       = aws_iam_role.this.name
}

output "log_group_name" {
  description = "CloudWatch Log Group 名"
  value       = aws_cloudwatch_log_group.this.name
}

output "log_group_arn" {
  description = "CloudWatch Log Group ARN"
  value       = aws_cloudwatch_log_group.this.arn
}
