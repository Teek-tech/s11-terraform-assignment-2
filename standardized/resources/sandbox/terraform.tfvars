# ============================================================================
# Terraform Values File - X11 Terraform Assignment Sandbox
# ============================================================================
# INSTRUCTIONS:
# 1. Populate the values below with your specific configuration
# 2. Keep this file in the sandbox resource directory
# 3. Update values before running 'terraform plan' or 'terraform apply'
# ============================================================================

# AWS Region where resources will be deployed
aws_region = "us-east-1"

# Environment name (used for tagging and naming)
environment = "sandbox"

# Project name (used for resource naming and tagging)
project_name = "x11"

# VPC CIDR block - Main VPC network range
vpc_cidr = "10.0.0.0/16"

# Availability Zones
availability_zones = ["us-east-1a", "us-east-1b"]

# Public Subnet CIDRs - Where the bastion host will be deployed
public_subnet_cidrs = ["10.0.1.0/24"]

# Private Subnet CIDRs - Where the application server will be deployed
private_subnet_cidrs = ["10.0.2.0/24"]

# EC2 Key Pair Name
# IMPORTANT: You must create this key pair in AWS before running terraform apply
# Create via AWS Console: EC2 > Key Pairs > Create Key Pair
# Or via AWS CLI: aws ec2 create-key-pair --key-name your-key-name
key_name = "sshLinux"

# Public instance type (bastion host)
public_instance_type = "t3.micro"

# Private instance type (application server)
private_instance_type = "t3.micro"

# Allowed SSH CIDR blocks for bastion access
# IMPORTANT: For security, restrict this to your IP address or VPN range
# Default 0.0.0.0/0 allows SSH from anywhere (NOT RECOMMENDED FOR PRODUCTION)
# Example: ["203.0.113.42/32"] for specific IP
# Example: ["10.0.0.0/8"] for internal network
allowed_ssh_cidrs = ["0.0.0.0/0", "105.112.17.54/32"]

# ============================================================================
# OPTIONAL: S3 Bucket Configuration
# Uncomment and modify if you want to customize S3 settings
# ============================================================================

# enable_s3_versioning = true
# enable_s3_encryption = true
# s3_encryption_algorithm = "AES256"  # or "aws:kms" for KMS
# s3_enable_public_access_block = true

# ============================================================================
# OPTIONAL: VPC Configuration
# Uncomment and modify for advanced VPC features
# ============================================================================

enable_versioning = true
enable_encryption = true
encryption_type = "AES256"  # or "aws:kms" for KMS
block_public_acls = true
block_public_policy = true
ignore_public_acls = true
restrict_public_buckets = true
force_ssl = true

enable_nat_gateway = true
single_nat_gateway = true  # Set to false for one NAT Gateway per AZ (higher availability)
enable_dns_support = true
enable_dns_hostnames = true
# nat_gateway_count = 1  # Set to AZ count for HA
# enable_vpn_gateway = false
# enable_flow_logs = false


public_ingress_rules = [
  {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "SSH from anywhere"
  },
  {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTP"
  }
]

egress_rules = [
  {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }
]
