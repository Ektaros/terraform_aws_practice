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

  db_name  = var.db_snapshot_identifier == null ? "appdb" : null
  username = var.db_snapshot_identifier == null ? "appuser" : null
  password = var.db_snapshot_identifier == null ? "app12345" : null # TODO Secrets Manager
  port     = 5432

  db_subnet_group_name   = aws_db_subnet_group.postgres.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  publicly_accessible       = false
  deletion_protection       = false
  skip_final_snapshot       = false
  final_snapshot_identifier = "${aws_db_instance.postgres.identifier}-final"

  tags = {
    Name = "training-postgres"
  }
}
