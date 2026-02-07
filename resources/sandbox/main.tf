terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "webforxbucket-terraform-state"
    key            = "webforxbucket-terraform-state/s11-assignment/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "webforxbucket-terraform-lock"
    encrypt        = true
  }
}

provider "aws" {
  region = var.aws_region
}

# VPC Module
module "vpc" {
  source = "../../modules/vpc"
  
  app_name    = var.app_name
  aws_region  = var.aws_region
  vpc_cidr    = var.vpc_cidr
  public_cidr = var.public_cidr
  private_cidr = var.private_cidr
}

# S3 Module
module "s3_bucket" {
  source = "../../modules/s3"
  
  bucket_name = "${var.app_name}-independent-bucket"
  aws_region  = var.aws_region
}

# EC2 Module
module "ec2_instances" {
  source = "../../modules/ec2"
  
  app_name          = var.app_name
  aws_region        = var.aws_region
  vpc_id           = module.vpc.vpc_id
  public_subnet_id  = module.vpc.public_subnet_id
  private_subnet_id = module.vpc.private_subnet_id
  key_name         = var.key_name
  local_ip         = var.local_ip
}