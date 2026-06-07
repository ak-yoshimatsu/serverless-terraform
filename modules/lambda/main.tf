# -----------------------------------------------------------------------------
# modules/lambda/main.tf
# Lambda function + IAM Role + CloudWatch Logs
# -----------------------------------------------------------------------------

locals {
  function_name = "${var.service_name}-${var.function_name}-${var.env}"
  log_group_name = "/aws/lambda/${local.function_name}"
}

# -----------------------------------------------------------------------------
# ZIP packaging
# -----------------------------------------------------------------------------

data "archive_file" "lambda_zip" {
  type        = "zip"
  source_dir  = var.source_dir
  output_path = "${path.module}/../../.build/${var.function_name}.zip"
}

# -----------------------------------------------------------------------------
# CloudWatch Log Group（Lambdaより先に作成して保持ポリシーを制御）
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_log_group" "this" {
  name              = local.log_group_name
  retention_in_days = var.log_retention_days

  tags = var.tags
}

# -----------------------------------------------------------------------------
# IAM Role
# -----------------------------------------------------------------------------

data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "this" {
  name               = "${local.function_name}-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json

  tags = var.tags
}

# CloudWatch Logs への書き込み権限
data "aws_iam_policy_document" "logs" {
  statement {
    effect = "Allow"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]
    resources = ["${aws_cloudwatch_log_group.this.arn}:*"]
  }
}

resource "aws_iam_policy" "logs" {
  name   = "${local.function_name}-logs-policy"
  policy = data.aws_iam_policy_document.logs.json

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "logs" {
  role       = aws_iam_role.this.name
  policy_arn = aws_iam_policy.logs.arn
}

# 追加ポリシー（S3, DynamoDB など環境ごとに渡す）
resource "aws_iam_role_policy_attachment" "additional" {
  for_each = toset(var.additional_policy_arns)

  role       = aws_iam_role.this.name
  policy_arn = each.value
}

# -----------------------------------------------------------------------------
# Lambda Function
# -----------------------------------------------------------------------------

resource "aws_lambda_function" "this" {
  function_name = local.function_name
  description   = var.description

  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  role    = aws_iam_role.this.arn
  handler = var.handler
  runtime = var.runtime

  memory_size = var.memory_size
  timeout     = var.timeout

  environment {
    variables = merge(
      {
        ENV          = var.env
        SERVICE_NAME = var.service_name
      },
      var.environment_variables
    )
  }

  # X-Ray トレーシング
  tracing_config {
    mode = var.tracing_mode
  }

  # CloudWatch Logsグループが先に存在することを保証
  depends_on = [
    aws_cloudwatch_log_group.this,
    aws_iam_role_policy_attachment.logs,
  ]

  tags = var.tags
}

# -----------------------------------------------------------------------------
# Lambda Permission（API Gatewayからの呼び出し許可）
# -----------------------------------------------------------------------------

resource "aws_lambda_permission" "api_gateway" {
  count = var.api_gateway_source_arn != null ? 1 : 0

  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.this.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = var.api_gateway_source_arn
}
