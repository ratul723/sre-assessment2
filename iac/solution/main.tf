terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

variable "region" {
  type        = string
  description = "AWS region"
  default     = "us-east-1"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type"
  default     = "t2.micro"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID where resources will be created"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID for EC2 instance"
}

resource "aws_security_group" "sg" {
  name        = "secure-sg"
  description = "Security group with restricted access"
  vpc_id      = var.vpc_id

  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description     = "Allow SSH from specific IP"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    cidr_blocks     = ["10.0.0.0/8"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "secure-sg"
  }
}

module "ec2_module" {
  source = "./modules/ec2"

  instance_type = var.instance_type
  subnet_id     = var.subnet_id
  sg_id         = aws_security_group.sg.id
  region        = var.region
}

output "ec2_dns" {
  description = "Public DNS of the EC2 instance"
  value       = module.ec2_module.public_dns
}

output "ec2_ip" {
  description = "Public IP of the EC2 instance"
  value       = module.ec2_module.public_ip
}

