# Common tags for all resources
locals {
  common_tags = {
    Environment = var.environment
    Project     = var.project
    ManagedBy   = "Terraform"
  }
}

# Jumpbox instance (Administration host)
module "jumpbox" {
  source = "./modules/ec2_instance"

  name         = "jumpbox"
  role         = "administration"
  ami_id       = var.aws_ami_id
  instance_type = "t3.nano"  # 1 vCPU, 512MB RAM (closest to requirements)
  key_name     = var.key_name
  subnet_id    = var.subnet_id
  vpc_id       = var.vpc_id
  associate_public_ip_address = true

  root_block_device = [
    {
      volume_size = 10  # 10GB storage
      volume_type = "gp3"
      encrypted   = true
    }
  ]

  tags = local.common_tags

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y git vim wget curl
              EOF
}

# Kubernetes server instance
module "kubernetes_server" {
  source = "./modules/ec2_instance"

  name         = "server"
  role         = "kubernetes-server"
  ami_id       = var.aws_ami_id
  instance_type = "t3.small"  # 1 vCPU, 2GB RAM
  key_name     = var.key_name
  subnet_id    = var.subnet_id
  vpc_id       = var.vpc_id
  associate_public_ip_address = true

  root_block_device = [
    {
      volume_size = 20  # 20GB storage
      volume_type = "gp3"
      encrypted   = true
    }
  ]

  tags = local.common_tags

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y docker git vim wget curl
              systemctl start docker
              systemctl enable docker
              EOF
}

# Kubernetes worker node 0
module "kubernetes_node_0" {
  source = "./modules/ec2_instance"

  name         = "node-0"
  role         = "kubernetes-worker"
  ami_id       = var.aws_ami_id
  instance_type = "t3.small"  # 1 vCPU, 2GB RAM
  key_name     = var.key_name
  subnet_id    = var.subnet_id
  vpc_id       = var.vpc_id
  associate_public_ip_address = true

  root_block_device = [
    {
      volume_size = 20  # 20GB storage
      volume_type = "gp3"
      encrypted   = true
    }
  ]

  tags = local.common_tags

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y docker git vim wget curl
              systemctl start docker
              systemctl enable docker
              EOF
}

# Kubernetes worker node 1
module "kubernetes_node_1" {
  source = "./modules/ec2_instance"

  name         = "node-1"
  role         = "kubernetes-worker"
  ami_id       = var.aws_ami_id
  instance_type = "t3.small"  # 1 vCPU, 2GB RAM
  key_name     = var.key_name
  subnet_id    = var.subnet_id
  vpc_id       = var.vpc_id
  associate_public_ip_address = true

  root_block_device = [
    {
      volume_size = 20  # 20GB storage
      volume_type = "gp3"
      encrypted   = true
    }
  ]

  tags = local.common_tags

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y docker git vim wget curl
              systemctl start docker
              systemctl enable docker
              EOF
} 