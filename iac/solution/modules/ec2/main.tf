variable "instance_type" {
  type        = string
  description = "EC2 instance type"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID for EC2 instance"
}

variable "sg_id" {
  type        = string
  description = "Security group ID"
}

variable "region" {
  type        = string
  description = "AWS region"
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "vm" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
  subnet_id     = var.subnet_id

  vpc_security_group_ids = [var.sg_id]

  tags = {
    Name = "ec2-instance"
  }
}

output "public_ip" {
  description = "Public IP address of the instance"
  value       = aws_instance.vm.public_ip
}

output "public_dns" {
  description = "Public DNS name of the instance"
  value       = aws_instance.vm.public_dns
}

output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.vm.id
}

