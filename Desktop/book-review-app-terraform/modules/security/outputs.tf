output "alb_public_sg_id" {
  value = module.alb_public_sg.security_group_id
}

output "web_sg_id" {
  value = module.web_sg.security_group_id
}

output "alb_internal_sg_id" {
  value = module.alb_internal_sg.security_group_id
}

output "app_sg_id" {
  value = module.app_sg.security_group_id
}

output "db_sg_id" {
  value = module.db_sg.security_group_id
}