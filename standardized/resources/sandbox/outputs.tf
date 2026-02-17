################################################################################
# VPC Outputs
################################################################################

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "public_subnet_id" {
  description = "Public subnet ID"
  value       = module.vpc.public_subnet_ids[0]
}

output "private_subnet_id" {
  description = "Private subnet ID"
  value       = module.vpc.private_subnet_ids[0]
}

output "nat_gateway_id" {
  description = "NAT Gateway ID"
  value       = module.vpc.nat_gateway_ids[0]
}

output "nat_gateway_public_ip" {
  description = "Public IP of NAT Gateway"
  value       = module.vpc.nat_gateway_public_ips[0]
}

################################################################################
# Security Group Outputs
################################################################################

output "public_security_group_id" {
  description = "Public security group ID"
  value       = aws_security_group.public.id
}

output "private_security_group_id" {
  description = "Private security group ID"
  value       = aws_security_group.private.id
}

################################################################################
# EC2 Public Instance Outputs
################################################################################

output "public_instance_id" {
  description = "Public EC2 instance ID (bastion host)"
  value       = module.ec2_public.instance_ids[0]
}

output "public_instance_public_ip" {
  description = "Public IP address of bastion host"
  value       = try(module.ec2_public.eip_addresses[0], module.ec2_public.instance_public_ips[0])
}

output "public_instance_private_ip" {
  description = "Private IP address of bastion host"
  value       = module.ec2_public.instance_private_ips[0]
}

output "bastion_ssh_connection" {
  description = "SSH command to connect to bastion host"
  value       = "ssh -i <key-path> ec2-user@${try(module.ec2_public.eip_addresses[0], module.ec2_public.instance_public_ips[0])}"
}

################################################################################
# EC2 Private Instance Outputs
################################################################################

output "private_instance_id" {
  description = "Private EC2 instance ID"
  value       = module.ec2_private.instance_ids[0]
}

output "private_instance_private_ip" {
  description = "Private IP address of instance"
  value       = module.ec2_private.instance_private_ips[0]
}

output "private_instance_subnet_id" {
  description = "Subnet ID of private instance"
  value       = module.ec2_private.instance_subnet_id[0]
}

output "private_ssh_from_bastion" {
  description = "SSH command from bastion to private instance"
  value       = "ssh -i <key-path> ec2-user@${module.ec2_private.instance_private_ips[0]}"
}

################################################################################
# S3 Bucket Outputs
################################################################################

output "s3_bucket_id" {
  description = "S3 bucket ID"
  value       = module.s3.bucket_id
}

output "s3_bucket_arn" {
  description = "S3 bucket ARN"
  value       = module.s3.bucket_arn
}

################################################################################
# Connectivity Validation
################################################################################

output "connectivity_test_instructions" {
  description = "Instructions for testing connectivity"
  value = <<-EOT
CONNECTIVITY TEST INSTRUCTIONS:
0. Copy your keys into the Bastion Host
   scp -i /path/to/sshLinux.pem /path/to/sshLinux.pem ec2-user@${try(module.ec2_public.eip_addresses[0], module.ec2_public.instance_public_ips[0])}:/home/ec2-user/
1. SSH to Bastion Host:
   ssh -i <key.pem> ec2-user@${try(module.ec2_public.eip_addresses[0], module.ec2_public.instance_public_ips[0])}

2. From Bastion Host, SSH to Private Instance:
   ssh -i <key.pem> ec2-user@${module.ec2_private.instance_private_ips[0]}

3. Verify NAT Gateway Connectivity:
   yum update -y

EXPECTED RESULTS:
✓ Step 1: Successfully connect from local machine to public instance
✓ Step 2: Successfully connect from public instance to private instance
✓ Step 3: Package updates successful (confirms internet access via NAT Gateway)
EOT
}

################################################################################
# Infrastructure Summary
################################################################################

output "infrastructure_summary" {
  description = "Complete infrastructure summary"
  value = {
    vpc = {
      vpc_id                = module.vpc.vpc_id
      cidr_block            = module.vpc.vpc_cidr_block
      public_subnet_id      = module.vpc.public_subnet_ids[0]
      private_subnet_id     = module.vpc.private_subnet_ids[0]
      nat_gateway_public_ip = module.vpc.nat_gateway_public_ips[0]
    }
    
    security_groups = {
      public_sg_id  = aws_security_group.public.id
      private_sg_id = aws_security_group.private.id
    }
    
    ec2_instances = {
      bastion_host = {
        instance_id           = module.ec2_public.instance_ids[0]
        public_ip             = try(module.ec2_public.eip_addresses[0], module.ec2_public.instance_public_ips[0])
        private_ip            = module.ec2_public.instance_private_ips[0]
        security_group        = aws_security_group.public.id
        instance_type         = var.public_instance_type
      }
      
      private_app_server = {
        instance_id    = module.ec2_private.instance_ids[0]
        private_ip     = module.ec2_private.instance_private_ips[0]
        security_group = aws_security_group.private.id
        instance_type  = var.private_instance_type
      }
    }
    
    s3_bucket = {
      bucket_id  = module.s3.bucket_id
      bucket_arn = module.s3.bucket_arn
    }
  }
}
