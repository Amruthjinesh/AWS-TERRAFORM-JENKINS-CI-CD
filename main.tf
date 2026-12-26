terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

provider "aws" {
  region = "eu-west-2"
}

data "aws_caller_identity" "me" {}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

resource "aws_security_group" "app" {
  name        = "capstone-app-sg"
  description = "Capstone app firewall"
  vpc_id      = "vpc-0595ca964bccbda24"

  ingress {
    description = "SSH from deploy agent"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["172.31.35.213/32"]
  }

  ingress {
    description = "Dashboard from inside the VPC"
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["172.31.0.0/16"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "capstone-app-sg"
    Project = "capstone"
  }
}

resource "aws_instance" "app" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  key_name               = "capstone-key"
  subnet_id              = "subnet-088a57fd8f68a280d"
  vpc_security_group_ids = [aws_security_group.app.id]

  tags = {
    Name    = "capstone-app"
    Project = "capstone"
  }
}

output "who_am_i" {
  value = data.aws_caller_identity.me.arn
}

output "app_private_ip" {
  value = aws_instance.app.private_ip
}
