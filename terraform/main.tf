terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# This Terraform skeleton prepares lightweight AWS infrastructure that can support
# an OpenShift helper or automation node. A real OCP 4.x platform can be an
# existing enterprise cluster, ROSA, CRC, or a lab cluster.
resource "aws_vpc" "devops_lab" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name        = "${var.project_name}-vpc"
    Environment = var.environment
  }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.devops_lab.id
  cidr_block              = var.public_subnet_cidr
  map_public_ip_on_launch = true

  tags = {
    Name        = "${var.project_name}-public-subnet"
    Environment = var.environment
  }
}

resource "aws_security_group" "helper_node" {
  name        = "${var.project_name}-helper-sg"
  description = "Security group placeholder for Jenkins, oc, Helm, and GitOps helper access"
  vpc_id      = aws_vpc.devops_lab.id

  ingress {
    description = "SSH from trusted admin CIDR"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  egress {
    description = "Allow outbound access for package installs and registry pulls"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project_name}-helper-sg"
    Environment = var.environment
  }
}

# Cost-safe placeholder: disabled by default. Set create_helper_node=true only in a lab account.
resource "aws_instance" "openshift_helper" {
  count                       = var.create_helper_node ? 1 : 0
  ami                         = var.helper_ami_id
  instance_type               = var.helper_instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.helper_node.id]
  associate_public_ip_address = true

  tags = {
    Name        = "${var.project_name}-helper-node"
    Environment = var.environment
    Purpose     = "OpenShift automation helper"
  }
}
