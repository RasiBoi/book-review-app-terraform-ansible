# 1. Master DB Instance
module "master" {
  source  = "terraform-aws-modules/rds/aws"
  version = "6.3.0"

  identifier = "${var.project_name}-master-db"

  engine               = "mysql"
  engine_version       = "8.0"
  family               = "mysql8.0"
  major_engine_version = "8.0"
  instance_class       = "db.t3.micro"

  allocated_storage     = 20
  max_allocated_storage = 100

  db_name  = var.db_name
  username = var.db_username
  port     = 3306
  password = var.db_password 
  
  # CRITICAL FIXES FOR FREE TIER & MODULE V6+
  multi_az                    = false
  backup_retention_period     = 1
  manage_master_user_password = false # Disables Secrets Manager conflict
  
  db_subnet_group_name   = var.db_subnet_group_name
  vpc_security_group_ids = [var.db_sg_id]

  maintenance_window      = "Mon:00:00-Mon:03:00"
  backup_window           = "03:00-06:00"
  skip_final_snapshot     = true 
}

# 2. Read Replica Instance
module "replica" {
  source  = "terraform-aws-modules/rds/aws"
  version = "6.3.0"

  identifier = "${var.project_name}-replica-db"

  replicate_source_db = module.master.db_instance_identifier

  engine               = "mysql"
  engine_version       = "8.0"
  family               = "mysql8.0"
  major_engine_version = "8.0"
  instance_class       = "db.t3.micro"

  allocated_storage     = 20
  max_allocated_storage = 100

  port = 3306

  # CRITICAL FIXES FOR READ REPLICA
  multi_az                    = false
  manage_master_user_password = false # Must be false for replicas
  vpc_security_group_ids      = [var.db_sg_id]
  
  create_db_option_group    = false
  create_db_parameter_group = false
  skip_final_snapshot       = true
  backup_retention_period   = 0 
}