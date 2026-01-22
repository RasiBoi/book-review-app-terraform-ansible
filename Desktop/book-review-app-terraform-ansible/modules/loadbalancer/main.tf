# 1. Public Load Balancer (Users -> Web Tier)
module "public_alb" {
  source  = "terraform-aws-modules/alb/aws"
  version = "9.4.0"

  name    = "${var.project_name}-public-alb"
  vpc_id  = var.vpc_id
  subnets = var.public_subnets
  security_groups = [var.alb_public_sg_id]

  enable_deletion_protection = false

  listeners = {
    http = {
      port     = 80
      protocol = "HTTP"
      forward = {
        target_group_key = "web_tg"
      }
    }
  }

  target_groups = {
    web_tg = {
      name_prefix      = "web-"
      protocol         = "HTTP"
      port             = 80
      target_type      = "instance"
      create_attachment = false   

      health_check = {
        enabled             = true
        interval            = 30
        path                = "/"
        port                = "traffic-port"
        healthy_threshold   = 3
        unhealthy_threshold = 3
        timeout             = 6
        matcher             = "200-399"
      }
    }
  }
}

# 2. Internal Load Balancer (Web Tier -> App Tier)
module "internal_alb" {
  source  = "terraform-aws-modules/alb/aws"
  version = "9.4.0"

  name    = "${var.project_name}-internal-alb"
  vpc_id  = var.vpc_id
  subnets = var.app_subnets
  internal = true
  security_groups = [var.alb_internal_sg_id]

  enable_deletion_protection = false

  listeners = {
    http = {
      port     = 80
      protocol = "HTTP"
      forward = {
        target_group_key = "app_tg"
      }
    }
  }

  target_groups = {
    app_tg = {
      name_prefix      = "app-"
      protocol         = "HTTP"
      port             = 3001
      target_type      = "instance"
      create_attachment = false   

      health_check = {
        enabled             = true
        interval            = 30
        path                = "/api/health"
        port                = "traffic-port"
        healthy_threshold   = 3
        unhealthy_threshold = 3
        matcher             = "200-399"
      }
    }
  }
}