output "ec2_public_ip" {
  description = "Public IP of the app server — visit http://<this>:3000"
  value       = aws_instance.app.public_ip
}

output "rds_endpoint" {
  description = "Postgres endpoint (only reachable from inside the VPC)"
  value       = aws_db_instance.postgres.address
}

output "database_url" {
  description = "Full connection string for Drizzle ORM"
  value       = "postgresql://${var.db_username}:${var.db_password}@${aws_db_instance.postgres.address}:5432/${var.db_name}"
  sensitive   = true
}
