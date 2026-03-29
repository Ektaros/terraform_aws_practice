resource "aws_secretsmanager_secret" "db_pass" {
  name                    = "myapp/db-pass"
  recovery_window_in_days = 0 # for practice
}

data "aws_secretsmanager_secret_version" "db_pass" {
  secret_id = aws_secretsmanager_secret.db_pass.id
}

resource "aws_iam_policy" "app_secrets_policy" {
  name = "myapp-secrets-access"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = ["secretsmanager:GetSecretValue"]
        Resource = [
          aws_secretsmanager_secret.db_pass.arn
        ]
      }
    ]
  })
}
