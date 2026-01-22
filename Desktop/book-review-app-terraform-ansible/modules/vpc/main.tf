module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "5.1.2" # Always pin versions in production

  name = "${var.project_name}-vpc"
  cidr = var.vpc_cidr

  azs             = var.azs
  
  # Requirement: 2 Public Subnets (Web Tier)
  public_subnets  = var.public_subnets
  
  # Requirement: 2 Private Subnets (App Tier)
  private_subnets = var.app_subnets
  
  # Requirement: 2 Private Subnets (Database Tier)
  database_subnets = var.db_subnets

  # Requirement: Production-ready networking
  enable_nat_gateway = true
  single_nat_gateway = true  # Creating 1 NAT GW to save costs (approx $30/mo). Set to false for full High Availability.
  enable_dns_hostnames = true
  enable_dns_support   = true

  # Tags for organization
  tags = {
    Terraform   = "true"
    Environment = var.environment
  }
}