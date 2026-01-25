output "public_alb_dns_name" {
  description = "Access your application here"
  value       = module.loadbalancer.public_alb_dns_name
}

output "internal_alb_dns_name" {
  description = "The internal load balancer DNS (for debugging)"
  value       = module.loadbalancer.internal_alb_dns_name
}

output "rds_master_endpoint" {
  description = "Database Master Endpoint"
  value       = module.database.master_endpoint
}

output "rds_replica_endpoint" {
  description = "Database Replica Endpoint"
  value       = module.database.replica_endpoint
}

output "frontend_public_ips" {
  description = "Frontend EC2 Public IPs"
  value       = module.compute.web_instance_public_ips
}

output "backend_private_ips" {
  description = "Backend EC2 Private IPs"
  value       = module.compute.app_instance_private_ips
}
