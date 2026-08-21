variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "eu-west-1" # Dublin
}

variable "project_name" {
  description = "Prefix used to tag/name all resources"
  type        = string
  default     = "wireframe-to-code"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet (EC2)"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR block for the private subnet (RDS)"
  type        = string
  default     = "10.0.2.0/24"
}

variable "private_subnet_cidr_b" {
  description = "Second private subnet CIDR (RDS requires 2 AZs for a subnet group)"
  type        = string
  default     = "10.0.3.0/24"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro" # free-tier eligible
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro" # free-tier eligible
}

variable "db_name" {
  description = "Postgres database name"
  type        = string
  default     = "wireframeapp"
}

variable "db_username" {
  description = "Postgres master username"
  type        = string
  default     = "appadmin"
}

variable "db_password" {
  description = "Postgres master password"
  type        = string
  sensitive   = true
  # No default on purpose — pass via terraform.tfvars (gitignored) or TF_VAR_db_password env var
}

variable "my_ip" {
  description = "Your IP address in CIDR form, for SSH access (e.g. 82.12.34.56/32). Get it from 'curl ifconfig.me'."
  type        = string
}

variable "key_pair_name" {
  description = "Name of an existing EC2 key pair for SSH access"
  type        = string
}
