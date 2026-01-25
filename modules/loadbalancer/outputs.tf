output "public_alb_dns_name" {
  value = module.public_alb.dns_name
}

output "internal_alb_dns_name" {
  value = module.internal_alb.dns_name
}

output "web_target_group_arn" {
  description = "The ARN of the Web Tier target group"
  value       = module.public_alb.target_groups["web_tg"].arn
}

output "app_target_group_arn" {
  description = "The ARN of the App Tier target group"
  value       = module.internal_alb.target_groups["app_tg"].arn
}