resource "aws_ssm_parameter" "app_env" {
  name  = "/myapp/app/env"
  type  = "String"
  value = "dev"
}

resource "aws_ssm_parameter" "db_user" {
  name  = "/myapp/db/user"
  type  = "String"
  value = "appuser"
}

resource "aws_iam_policy" "app_params_access" {
  name = "myapp-params-access"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ssm:GetParameter",
          "ssm:GetParameters"
        ]
        Resource = [
          aws_ssm_parameter.app_env.arn,
          aws_ssm_parameter.db_user.arn,
        ]
      }
    ]
  })
}