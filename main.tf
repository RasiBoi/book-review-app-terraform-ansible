module "vpc" {
  source = "./modules/vpc"

  project_name = "book-review"
  environment  = "dev"
  vpc_cidr     = "10.0.0.0/16"
  azs          = ["us-east-1a", "us-east-1b"]

  # IP Calculation Pattern:
  # 10.0.1.0/24 & 10.0.2.0/24 -> Public (Web)
  # 10.0.3.0/24 & 10.0.4.0/24 -> Private (App)
  # 10.0.5.0/24 & 10.0.6.0/24 -> Private (DB)

  public_subnets = ["10.0.1.0/24", "10.0.2.0/24"]
  app_subnets    = ["10.0.3.0/24", "10.0.4.0/24"]
  db_subnets     = ["10.0.5.0/24", "10.0.6.0/24"]
}

module "security" {
  source = "./modules/security"

  vpc_id = module.vpc.vpc_id 
}

module "database" {
  source = "./modules/database"

  project_name = "book-review"
  
  # Inputs from other modules
  db_subnet_group_name = module.vpc.db_subnet_group_name
  db_sg_id             = module.security.db_sg_id
  
  # DB Credentials (In real life, use tfvars or Secrets Manager)
  db_name     = "bookreviewdb"
  db_username = "adminuser"
  db_password = "SecurePassword123!" 
}

module "loadbalancer" {
  source = "./modules/loadbalancer"

  project_name = "book-review"
  vpc_id       = module.vpc.vpc_id
  
  # Networking inputs
  public_subnets = module.vpc.public_subnets
  app_subnets    = module.vpc.app_subnets
  
  # Security inputs
  alb_public_sg_id   = module.security.alb_public_sg_id
  alb_internal_sg_id = module.security.alb_internal_sg_id
}

module "compute" {
  source = "./modules/compute"

  project_name = "book-review"
  
  # Network & Security
  public_subnets = module.vpc.public_subnets
  app_subnets    = module.vpc.app_subnets
  web_sg_id      = module.security.web_sg_id
  app_sg_id      = module.security.app_sg_id

  # Load Balancer Connections
  web_tg_arn       = module.loadbalancer.web_target_group_arn
  app_tg_arn       = module.loadbalancer.app_target_group_arn
  internal_alb_dns = module.loadbalancer.internal_alb_dns_name

  # Database Connections
  # NOTE: In real life, don't pass passwords like this. Use Secrets Manager.
  db_endpoint = split(":", module.database.master_endpoint)[0] # Removes port :3306
  db_user     = "adminuser"      # Must match what you set in database module
  db_password = "SecurePassword123!" 
  db_name     = "bookreviewdb"
}
# Generate Ansible Inventory dynamically
resource "local_file" "ansible_inventory" {
  content = templatefile("${path.root}/ansible/inventory.tpl", {
    frontend_ips = module.compute.web_instance_public_ips
    backend_ips  = module.compute.app_instance_private_ips
  })
  filename = "${path.root}/ansible/inventory.ini"
}

# Generate Ansible variables file with dynamic values
resource "local_file" "ansible_vars" {
  content = <<-EOT
    ---
    db_host: "${split(":", module.database.master_endpoint)[0]}"
    db_user: "adminuser"
    db_password: "SecurePassword123!"
    db_name: "bookreviewdb"
    backend_alb_dns: "${module.loadbalancer.internal_alb_dns_name}"
  EOT
  filename = "${path.root}/ansible/group_vars/all.yml"
}
