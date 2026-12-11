terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # State remoto no S3 (aula 05): bucket e key vêm do "terraform init -backend-config=..."
  backend "s3" {}
}

provider "aws" {
  region = var.aws_region
}

# AMI mais recente do Amazon Linux 2023 (usada quando ami_id não é informado)
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

# Security Group para o serviço de notificações
resource "aws_security_group" "notifications" {
  name        = "technova-notifications-${var.environment}-sg"
  description = "Security group para technova-notifications (${var.environment})"

  ingress {
    description = "HTTP do servico"
    from_port   = 3001
    to_port     = 3001
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH para deploy"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "technova-notifications-${var.environment}-sg"
    Project     = "technova"
    Service     = "notifications"
    Environment = var.environment
  }
}

# EC2 para technova-notifications
resource "aws_instance" "notifications" {
  ami                    = coalesce(var.ami_id, data.aws_ami.al2023.id)
  instance_type          = "t2.micro"
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.notifications.id]

  # Learner Lab: perfil pré-existente que permite o docker pull do ECR
  iam_instance_profile = "LabInstanceProfile"

  user_data = templatefile("${path.module}/userdata.sh", {
    docker_image = var.docker_image
    service_port = 3001
    aws_region   = var.aws_region
  })

  tags = {
    Name        = "technova-notifications-${var.environment}"
    Project     = "technova"
    Service     = "notifications"
    Environment = var.environment
  }
}
