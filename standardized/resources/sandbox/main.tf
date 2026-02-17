terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Uncomment to enable remote state
  # backend "s3" {
  #   bucket         = "terraform-state-bucket"
  #   key            = "sandbox/terraform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "terraform-locks"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "X11-Standaized-Infrastructure"
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}

################################################################################
# Data Sources
################################################################################

data "aws_caller_identity" "current" {}

# Get latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

################################################################################
# VPC Module
################################################################################

module "vpc" {
  source = "../../modules/vpc"

  name                 = var.project_name
  cidr_block           = var.vpc_cidr
  azs                  = var.availability_zones
  public_subnets       = var.public_subnet_cidrs
  private_subnets      = var.private_subnet_cidrs
  database_subnets     = []
  enable_nat_gateway   = var.enable_nat_gateway
  single_nat_gateway   = var.single_nat_gateway
  enable_dns_support   = var.enable_dns_support
  enable_dns_hostnames = var.enable_dns_hostnames

  tags = {
    Name        = "${var.project_name}-vpc"
    Environment = var.environment
  }
}

################################################################################
# Security Groups
################################################################################

# Public Security Group (Bastion Host)
# resource "aws_security_group" "public" {
#   name_prefix = "${var.project_name}-public-"
#   description = "Security group for public bastion host"
#   vpc_id      = module.vpc.vpc_id

#   ingress {
#     from_port   = 22
#     to_port     = 22
#     protocol    = "tcp"
#     cidr_blocks = var.allowed_ssh_cidrs
#     description = "SSH from local machine"
#   }

#   egress {
#     from_port   = 0
#     to_port     = 0
#     protocol    = "-1"
#     cidr_blocks = ["0.0.0.0/0"]
#     description = "Allow all outbound traffic"
#   }

#   tags = {
#     Name = "${var.project_name}-public-sg"
#   }
# }

# # Private Security Group
# resource "aws_security_group" "private" {
#   name_prefix = "${var.project_name}-private-"
#   description = "Security group for private EC2 instance"
#   vpc_id      = module.vpc.vpc_id

#   ingress {
#     from_port       = 22
#     to_port         = 22
#     protocol        = "tcp"
#     security_groups = [aws_security_group.public.id]
#     description     = "SSH from bastion host"
#   }

#   egress {
#     from_port   = 0
#     to_port     = 0
#     protocol    = "-1"
#     cidr_blocks = ["0.0.0.0/0"]
#     description = "Allow all outbound traffic (through NAT)"
#   }

#   tags = {
#     Name = "${var.project_name}-private-sg"
#   }
# }

# Public Security Group (Bastion Host)
resource "aws_security_group" "public" {
  name_prefix = "${var.project_name}-public-"
  description = "Security group for public bastion host"
  vpc_id      = module.vpc.vpc_id

  dynamic "ingress" {
    for_each = var.public_ingress_rules
    content {
      from_port   = ingress.value.from_port
      to_port     = ingress.value.to_port
      protocol    = ingress.value.protocol
      cidr_blocks = ingress.value.cidr_blocks
      description = ingress.value.description
    }
  }

  dynamic "egress" {
    for_each = var.egress_rules
    content {
      from_port   = egress.value.from_port
      to_port     = egress.value.to_port
      protocol    = egress.value.protocol
      cidr_blocks = egress.value.cidr_blocks
      description = egress.value.description
    }
  }

  tags = {
    Name = "${var.project_name}-public-sg"
  }
}


# Private Security Group
resource "aws_security_group" "private" {
  name_prefix = "${var.project_name}-private-"
  description = "Security group for private EC2 instance"
  vpc_id      = module.vpc.vpc_id

  # SSH from bastion host (public security group)
  ingress {
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.public.id]
    description     = "SSH from bastion host"
  }

  # All outbound traffic (via NAT Gateway)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = {
    Name = "${var.project_name}-private-sg"
  }
}




################################################################################
# EC2 Instances
################################################################################

# Public EC2 Instance (Bastion Host)
module "ec2_public" {
  source = "../../modules/ec2"

  name             = "${var.project_name}-public"
  environment      = var.environment
  instance_count   = 1
  instance_type    = var.public_instance_type
  ami              = data.aws_ami.amazon_linux_2.id
  subnet_id        = module.vpc.public_subnet_ids[0]
  key_name         = var.key_name
  monitoring       = true

  associate_public_ip_address = true
  security_group_ids          = [aws_security_group.public.id]

  root_volume_size      = 20
  root_volume_type      = "gp3"
  root_volume_encrypted = true

  tags = {
    Name = "${var.project_name}-bastion"
    Tier = "Public"
    Role = "BastionHost"
  }
}

# Private EC2 Instance
module "ec2_private" {
  source = "../../modules/ec2"

  name             = "${var.project_name}-private"
  environment      = var.environment
  instance_count   = 1
  instance_type    = var.private_instance_type
  ami              = data.aws_ami.amazon_linux_2.id
  subnet_id        = module.vpc.private_subnet_ids[0]
  key_name         = var.key_name
  monitoring       = true

  associate_public_ip_address = false
  security_group_ids          = [aws_security_group.private.id]

  root_volume_size      = 20
  root_volume_type      = "gp3"
  root_volume_encrypted = true

  tags = {
    Name = "${var.project_name}-app-server"
    Tier = "Private"
    Role = "ApplicationServer"
  }
}

################################################################################
# S3 Bucket
################################################################################

module "s3" {
  source = "../../modules/s3"

  bucket_name             = "${var.project_name}-data-${data.aws_caller_identity.current.account_id}"
  environment             = var.environment
  enable_versioning       = true
  enable_encryption       = true
  encryption_type         = "AES256"
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
  force_ssl               = true

  tags = {
    Name        = "${var.project_name}-data-bucket"
    Environment = var.environment
  }
}
