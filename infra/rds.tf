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

resource "aws_rds_cluster" "postgres" {
  cluster_identifier = "training-postgres"
  engine             = "aurora-postgresql"
  engine_version     = "17"

  snapshot_identifier = var.db_snapshot_identifier

  database_name              = "appdb"
  master_username            = aws_ssm_parameter.db_user.value
  master_password_wo         = data.aws_secretsmanager_secret_version.db_pass.secret_string
  master_password_wo_version = 1

  port = 5432

  db_subnet_group_name   = aws_db_subnet_group.postgres.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  deletion_protection       = false
  skip_final_snapshot       = false
  final_snapshot_identifier = "training-postgres-final-2"

  tags = {
    Name = "training-postgres"
  }
}

resource "aws_rds_cluster_instance" "postgres" {
  count = 3

  identifier         = "training-postgres-${count.index + 1}"
  cluster_identifier = aws_rds_cluster.postgres.id

  instance_class      = "db.t3.medium"
  engine              = aws_rds_cluster.postgres.engine
  engine_version      = aws_rds_cluster.postgres.engine_version
  publicly_accessible = false

  tags = {
    Name = "training-postgres-${count.index + 1}"
  }
}
