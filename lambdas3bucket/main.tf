resource "aws_s3_bucket" "name" {
  bucket = "lambda-s3-ajay-2026"
}

resource "aws_s3_object" "name" {
    bucket = aws_s3_bucket.name.id
    key="lambda/lambda_function.zip"
    source = "lambda_function.zip"

  
}

resource "aws_iam_role" "lambda_role" {
  name = "my-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "lambda.amazonaws.com"
      }

      Action = "sts:AssumeRole"
    }]
  })
}



resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role = aws_iam_role.lambda_role.name

  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}



resource "aws_lambda_function" "name" {

  function_name = "my-lambda"

  role = aws_iam_role.lambda_role.arn

  handler = "lambda_function.lambda_handler"

  runtime = "python3.12"

  timeout     = 90
  memory_size = 128

  s3_bucket = aws_s3_bucket.name.id

  s3_key = aws_s3_object.name.key

  source_code_hash = filebase64sha256("lambda_function.zip")
}