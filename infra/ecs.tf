resource "aws_ecs_cluster" "main" {
  name = "training-cluster"
}

resource "aws_cloudwatch_log_group" "ecs_app" {
  name              = "/ecs/my-python-api"
  retention_in_days = 1
}

resource "aws_iam_role" "ecs_task_execution_role" {
  name = "ecs-task-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution_role_policy" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role_policy_attachment" "ecs_task_ssm_access_policy" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = aws_iam_policy.app_params_access.arn
}

resource "aws_iam_role_policy_attachment" "ecs_task_secret_access_policy" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = aws_iam_policy.app_secrets_policy.arn
}

resource "aws_ecs_task_definition" "app" {
  family                   = "my-python-api"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn

  container_definitions = jsonencode([
    {
      name      = "my-python-api"
      image     = "${aws_ecr_repository.app.repository_url}:${var.docker_image_version}"
      essential = true

      portMappings = [
        {
          containerPort = 8000
          hostPort      = 8000
          protocol      = "tcp"
        }
      ]

      environment = [
        {
          name  = "DB_WRITE_HOST"
          value = aws_rds_cluster.postgres.endpoint
        },
        {
          name  = "DB_READ_HOST"
          value = aws_rds_cluster.postgres.reader_endpoint
        },
        {
          name  = "DB_NAME"
          value = aws_rds_cluster.postgres.database_name
        },
        {
          name  = "DB_PORT"
          value = tostring(aws_rds_cluster.postgres.port)
        },
      ]

      secrets = [
        {
          name      = "APP_ENV"
          valueFrom = aws_ssm_parameter.app_env.arn
        },
        {
          name      = "DB_USERNAME"
          valueFrom = aws_ssm_parameter.db_user.arn
        },
        {
          name      = "DB_PASSWORD"
          valueFrom = aws_secretsmanager_secret.db_pass.arn
        },
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.ecs_app.name
          awslogs-region        = "eu-central-1"
          awslogs-stream-prefix = "ecs"
        }
      }
    }
  ])
}

resource "aws_ecs_service" "app2" {
  name            = "my-python-api-service2"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.app.arn
  desired_count   = 3
  launch_type     = "FARGATE"

  network_configuration {
    subnets = [
      aws_subnet.private_a.id,
      aws_subnet.private_b.id
    ]
    security_groups  = [aws_security_group.ecs.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.app.arn
    container_name   = "my-python-api"
    container_port   = 8000
  }

  depends_on = [aws_lb_listener.http]
}
