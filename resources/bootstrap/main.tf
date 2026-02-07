terraform {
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

# Backend Module - Creates S3 and DynamoDB for state management
module "backend" {
  source = "../../modules/backend"
  
  app_name  = var.app_name
  environment = "bootstrap"
}