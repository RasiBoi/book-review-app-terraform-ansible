variable "instance_count" {
  default = 2
}

# 1. Get the latest Ubuntu 22.04 AMI dynamically
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical (Official Ubuntu Owner)

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# 2. Frontend Instances (Web Tier)
module "web_instances" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "5.5.0"

  count = var.instance_count
  name  = "${var.project_name}-web-${count.index}"

  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.micro"
  key_name      = "book-review-key"
  
  # CRITICAL FIX: Gives the instance a Public IP so it can:
  # 1. Access the internet (to install Nginx/Node)
  # 2. Accept your SSH connection
  associate_public_ip_address = true 

  vpc_security_group_ids = [var.web_sg_id]
  subnet_id              = var.public_subnets[count.index % length(var.public_subnets)]

  tags = {
    Name = "${var.project_name}-web-${count.index}"
    Tier = "Web"
    Role = "frontend"
  }
}

# 3. Backend Instances (App Tier)
# Kept private (no public IP) to meet assignment requirements.
module "app_instances" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "5.5.0"

  count = var.instance_count
  name  = "${var.project_name}-app-${count.index}"

  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.micro"
  key_name      = "book-review-key"

  vpc_security_group_ids = [var.app_sg_id]
  subnet_id              = var.app_subnets[count.index % length(var.app_subnets)]

  tags = {
    Name = "${var.project_name}-app-${count.index}"
    Tier = "App"
    Role = "backend"
  }
}

# Attachments
resource "aws_lb_target_group_attachment" "web_tg_attachment" {
  count            = var.instance_count
  target_group_arn = var.web_tg_arn
  target_id        = module.web_instances[count.index].id
  port             = 80
}

resource "aws_lb_target_group_attachment" "app_tg_attachment" {
  count            = var.instance_count
  target_group_arn = var.app_tg_arn
  target_id        = module.app_instances[count.index].id
  port             = 3001
}