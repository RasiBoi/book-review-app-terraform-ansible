variable "project_name" {
  description = "Project name to be used for tagging"
  type        = string
}

variable "environment" {
  description = "Environment (dev, prod)"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "azs" {
  description = "Availability Zones"
  type        = list(string)
}

variable "public_subnets" {
  description = "CIDR ranges for public subnets (Web Tier)"
  type        = list(string)
}

variable "app_subnets" {
  description = "CIDR ranges for private subnets (App Tier)"
  type        = list(string)
}

variable "db_subnets" {
  description = "CIDR ranges for database subnets (DB Tier)"
  type        = list(string)
}