output "ecr_repository_url" {
  value = aws_ecr_repository.app.repository_url
}

output "db_endpoint" {
  value = aws_rds_cluster.postgres.endpoint
}

output "db_reader_ndpoint" {
  value = aws_rds_cluster.postgres.reader_endpoint
}

output "db_port" {
  value = aws_rds_cluster.postgres.port
}

output "database_name" {
  value = aws_rds_cluster.postgres.database_name
}

output "bastion_public_ip" {
  value = aws_instance.bastion.public_ip
}

output "alb_dns_name" {
  value = aws_lb.app.dns_name
}