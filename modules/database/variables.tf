variable "project_name" {}

variable "db_name" {
  description = "Name of the database to create"
  type        = string
}

variable "db_username" {
  description = "Username for the master DB user"
  type        = string
}

variable "db_password" {
  description = "Password for the master DB user"
  type        = string
  sensitive   = true # Hides output in CLI
}

variable "db_subnet_group_name" {
  description = "The name of the subnet group created in the VPC module"
  type        = string
}

variable "db_sg_id" {
  description = "The ID of the Database Security Group"
  type        = string
}