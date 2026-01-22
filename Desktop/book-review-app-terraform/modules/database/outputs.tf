output "master_endpoint" {
  description = "The connection endpoint for the master DB"
  value       = module.master.db_instance_endpoint
}

output "replica_endpoint" {
  description = "The connection endpoint for the replica DB"
  value       = module.replica.db_instance_endpoint
}