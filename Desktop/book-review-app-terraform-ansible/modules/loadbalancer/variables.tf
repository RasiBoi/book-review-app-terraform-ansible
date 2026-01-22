variable "project_name" {}
variable "vpc_id" {}

variable "public_subnets" {
  description = "List of public subnets for Public ALB"
  type        = list(string)
}

variable "app_subnets" {
  description = "List of private subnets for Internal ALB"
  type        = list(string)
}

variable "alb_public_sg_id" {
  description = "Security Group ID for Public ALB"
  type        = string
}

variable "alb_internal_sg_id" {
  description = "Security Group ID for Internal ALB"
  type        = string
}