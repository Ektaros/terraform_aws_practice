resource "aws_db_subnet_group" "postgres" {
  name = "training-postgres-subnet-group"
  subnet_ids = [
    aws_subnet.private_a.id,
    aws_subnet.private_b.id
  ]

  tags = {
    Name = "training-postgres-subnet-group"
  }
}

resource "aws_db_instance" "postgres" {
  identifier        = "training-postgres"
  engine            = "postgres"
  engine_version    = "18"
  instance_class    = "db.t3.micro"
  allocated_storage = 20

  snapshot_identifier = var.db_snapshot_identifier

  db_name  = "appdb"
  username = aws_ssm_parameter.db_user.value 
  password_wo         =  data.aws_secretsmanager_secret_version.db_pass.secret_string
  password_wo_version = 1

  port     = 5432

  db_subnet_group_name   = aws_db_subnet_group.postgres.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  publicly_accessible       = false
  deletion_protection       = false
  skip_final_snapshot       = false
  final_snapshot_identifier = "training-postgres-final-2"

  tags = {
    Name = "training-postgres"
  }
}