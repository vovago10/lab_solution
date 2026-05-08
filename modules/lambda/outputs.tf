output "invoke_arn" {
  description = "ARN для виклику функції з API Gateway"
  value       = aws_lambda_function.this.invoke_arn
}

output "function_name" {
  description = "Ім'я створеної Lambda-функції"
  value       = aws_lambda_function.this.function_name
}