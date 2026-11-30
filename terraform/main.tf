# main.tf

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.0"
    }
  }
}

 locals {
     emulator_endpoint = "https://127.0.0.1:9297"
   }

# Configure the AWS Provider
provider "aws" {
  region = "us-east-1" # You can change this region
  skip_credentials_validation = true
  skip_requesting_account_id = true
  skip_metadata_api_check = true
  s3_use_path_style = true
  
  endpoints {
     iam = local.emulator_endpoint
     sts = local.emulator_endpoint
     lambda = local.emulator_endpoint
   }
}

# 1. IAM Role for Lambda Execution
resource "aws_iam_role" "lambda_exec_role" {
  name = "lambda_hello_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action = "sts:AssumeRole",
      Effect = "Allow",
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

# 2. IAM Policy Attachment (Allowing Lambda to write logs to CloudWatch)
resource "aws_iam_role_policy_attachment" "lambda_logs_attach" {
  role       = aws_iam_role.lambda_exec_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# 3. The Lambda Function Resource
resource "aws_lambda_function" "hello_lambda" {
  function_name = "hello_world_lambda"
  # We rely on the zip file being created by a local process beforehand
  filename = "../apps/build/lambda_function.zip"
  handler = "lambda_function.lambda_handler"
  runtime = "python3.10" 
  # We use a placeholder hash, as programmatic creation is impossible in this environment.
  source_code_hash = "a_fixed_placeholder_hash" 
  
  role = aws_iam_role.lambda_exec_role.arn
}
