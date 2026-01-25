output "web_instance_public_ips" {
  description = "Public IPs of frontend instances"
  value       = module.web_instances[*].public_ip
}

output "app_instance_private_ips" {
  description = "Private IPs of backend instances"
  value       = module.app_instances[*].private_ip
}

output "web_instance_ids" {
  description = "IDs of frontend instances"
  value       = module.web_instances[*].id
}

output "app_instance_ids" {
  description = "IDs of backend instances"
  value       = module.app_instances[*].id
}
