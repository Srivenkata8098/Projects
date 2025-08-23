provider "aws" {
  region = "us-east-1"
}

resource "aws_sns_topic" "sns_topic" {
  name = "my_sns_topic"
}
resource "aws_sqs_queue" "sqs_queue" {
  name = "my_sqs_queue"
}


data "aws_iam_role" "iam_role" {
  name = "lambda-execution-role"
}
resource "aws_lambda_function" "lambda_function1" {
  function_name    = "log_function"
  handler          = "index.handler"
  runtime          = "python3.12"
  role             = data.aws_iam_role.iam_role.arn
  filename         = "lambda-log-order.zip"
  source_code_hash = filebase64sha256("lambda-log-order.zip")
  environment {
    variables = {
      SNS_TOPIC_ARN = aws_sns_topic.sns_topic.arn
    }
  }
}

resource "aws_lambda_function" "process_order" {
  function_name    = "process_order"
  handler          = "index.handler"
  runtime          = "python3.12"
  role             = data.aws_iam_role.iam_role.arn
  filename         = "lambda-process-order.zip"
  source_code_hash = filebase64sha256("lambda-process-order.zip")
  environment {
    variables = {
      SES_EMAIL = "narayana8098@gmail.com"
    }
  }
}
resource "aws_sns_topic_subscription" "sns-to-sqs" {
  topic_arn = aws_sns_topic.sns_topic.arn
  protocol  = "sqs"
  endpoint  = aws_sqs_queue.sqs_queue.arn
}

resource "aws_lambda_permission" "allow_sns" {
  statement_id  = "AllowExecutionFromSNS"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.lambda_function1.function_name
  principal     = "sns.amazonaws.com"
  source_arn    = aws_sns_topic.sns_topic.arn

}
resource "aws_lambda_permission" "allow_sqs" {
  statement_id  = "AllowSQStoInvoke"
  function_name = aws_lambda_function.process_order.function_name
  action        = "lambda:InvokeFunction"
  principal     = "sqs.amazonaws.com"
  source_arn    = aws_sqs_queue.sqs_queue.arn
}
resource "aws_lambda_event_source_mapping" "sqs-to_lambda" {
  event_source_arn = aws_sqs_queue.sqs_queue.arn
  function_name    = aws_lambda_function.process_order.function_name
  batch_size       = 10
  enabled          = true
  depends_on       = [aws_lambda_permission.allow_sqs]

}
resource "aws_sns_topic_subscription" "sns-to-lambda" {
  topic_arn = aws_sns_topic.sns_topic.arn
  protocol  = "lambda"
  endpoint  = aws_lambda_function.lambda_function1.arn
}
