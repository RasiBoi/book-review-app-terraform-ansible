# 1. Public ALB Security Group (Internet facing)
module "alb_public_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "5.1.0"

  name        = "public-alb-sg"
  description = "Allow HTTP from anywhere"
  vpc_id      = var.vpc_id

  # Ingress: Allow Port 80 from the world
  ingress_cidr_blocks = ["0.0.0.0/0"]
  ingress_rules       = ["http-80-tcp"]
  
  # Egress: Allow all outbound
  egress_rules        = ["all-all"]
}

# 2. Web Tier Security Group (Frontend VMs)
module "web_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "5.1.0"

  name        = "web-tier-sg"
  description = "Allow traffic from Public ALB"
  vpc_id      = var.vpc_id

  # Ingress 1: Only allow HTTP (80) traffic from the Public ALB
  computed_ingress_with_source_security_group_id = [
    {
      rule                     = "http-80-tcp"
      source_security_group_id = module.alb_public_sg.security_group_id
    }
  ]
  number_of_computed_ingress_with_source_security_group_id = 1

  # Ingress 2: Allow SSH (22) from Anywhere (For Debugging)
  ingress_with_cidr_blocks = [
    {
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      description = "SSH Access"
      cidr_blocks = "0.0.0.0/0"
    }
  ]

  egress_rules = ["all-all"]
}

# 3. Internal ALB Security Group (Between Web and App)
module "alb_internal_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "5.1.0"

  name        = "internal-alb-sg"
  description = "Allow traffic from Web Tier"
  vpc_id      = var.vpc_id

  # Ingress: Only allow traffic from Web Tier VMs
  computed_ingress_with_source_security_group_id = [
    {
      rule                     = "http-80-tcp" # ALBs usually listen on 80 internally
      source_security_group_id = module.web_sg.security_group_id
    }
  ]
  number_of_computed_ingress_with_source_security_group_id = 1

  egress_rules = ["all-all"]
}

# 4. App Tier Security Group (Backend Node.js)
module "app_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "5.1.0"

  name        = "app-tier-sg"
  description = "Allow traffic from Internal ALB on Port 3001"
  vpc_id      = var.vpc_id

  # Ingress 1: Only allow traffic from Internal ALB
  computed_ingress_with_source_security_group_id = [
    {
      from_port                = 3001
      to_port                  = 3001
      protocol                 = "tcp"
      description              = "Node.js Port"
      source_security_group_id = module.alb_internal_sg.security_group_id
    }
  ]
  number_of_computed_ingress_with_source_security_group_id = 1

  # Ingress 2: Allow SSH from Anywhere (For Ansible Configuration)
  ingress_with_cidr_blocks = [
    {
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      description = "SSH Access"
      cidr_blocks = "0.0.0.0/0"
    }
  ]

  egress_rules = ["all-all"]
}

# 5. Database Security Group (RDS)
module "db_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "5.1.0"

  name        = "db-tier-sg"
  description = "Allow traffic from App Tier on Port 3306"
  vpc_id      = var.vpc_id

  # Ingress: Only allow traffic from App Tier VMs
  computed_ingress_with_source_security_group_id = [
    {
      rule                     = "mysql-tcp"
      source_security_group_id = module.app_sg.security_group_id
    }
  ]
  number_of_computed_ingress_with_source_security_group_id = 1

  egress_rules = ["all-all"]
}