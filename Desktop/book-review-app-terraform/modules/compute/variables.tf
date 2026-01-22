variable "project_name" {}
variable "public_subnets" { type = list(string) }
variable "app_subnets"    { type = list(string) }
variable "web_sg_id"      {}
variable "app_sg_id"      {}

variable "web_tg_arn"     { description = "ARN of Web Target Group" }
variable "app_tg_arn"     { description = "ARN of App Target Group" }

# Data for Scripts
variable "internal_alb_dns" {}
variable "db_endpoint"      {}
variable "db_user"          {}
variable "db_password"      {}
variable "db_name"          {}