################################################################################
# VPC Outputs
# All outputs use try() functions where appropriate to handle optional resources (like VPN Gateway, Flow Logs, and DB Subnet Group) that are only created when enabled.
################################################################################

output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.main.id
}

output "vpc_arn" {
  description = "The ARN of the VPC"
  value       = aws_vpc.main.arn
}

output "vpc_cidr_block" {
  description = "The CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}

output "vpc_ipv6_cidr_block" {
  description = "The IPv6 CIDR block of the VPC"
  value       = try(aws_vpc_ipv6_cidr_block_association.main[0].ipv6_cidr_block, null)
}

output "vpc_secondary_cidr_blocks" {
  description = "The secondary CIDR blocks of the VPC"
  value       = try(aws_vpc_ipv4_cidr_block_association.secondary[*].cidr_block, [])
}

output "vpc_instance_tenancy" {
  description = "The instance tenancy of the VPC"
  value       = aws_vpc.main.instance_tenancy
}

output "vpc_enable_dns_support" {
  description = "Whether DNS support is enabled in the VPC"
  value       = aws_vpc.main.enable_dns_support
}

output "vpc_enable_dns_hostnames" {
  description = "Whether DNS hostnames are enabled in the VPC"
  value       = aws_vpc.main.enable_dns_hostnames
}

################################################################################
# Internet Gateway Outputs
################################################################################

output "internet_gateway_id" {
  description = "The ID of the Internet Gateway"
  value       = aws_internet_gateway.main.id
}

output "internet_gateway_arn" {
  description = "The ARN of the Internet Gateway"
  value       = aws_internet_gateway.main.arn
}

################################################################################
# Public Subnet Outputs
################################################################################

output "public_subnet_ids" {
  description = "List of IDs of public subnets"
  value       = aws_subnet.public[*].id
}

output "public_subnet_cidr_blocks" {
  description = "List of CIDR blocks of public subnets"
  value       = aws_subnet.public[*].cidr_block
}

output "public_subnets_by_az" {
  description = "Map of public subnet IDs by availability zone"
  value = {
    for subnet in aws_subnet.public : subnet.availability_zone => subnet.id
  }
}

output "public_subnets_info" {
  description = "Detailed information about public subnets"
  value = [
    for subnet in aws_subnet.public : {
      id                = subnet.id
      cidr_block        = subnet.cidr_block
      availability_zone = subnet.availability_zone
      ipv6_cidr_block   = subnet.ipv6_cidr_block
    }
  ]
}

################################################################################
# Private Subnet Outputs
################################################################################

output "private_subnet_ids" {
  description = "List of IDs of private subnets"
  value       = aws_subnet.private[*].id
}

output "private_subnet_cidr_blocks" {
  description = "List of CIDR blocks of private subnets"
  value       = aws_subnet.private[*].cidr_block
}

output "private_subnets_by_az" {
  description = "Map of private subnet IDs by availability zone"
  value = {
    for subnet in aws_subnet.private : subnet.availability_zone => subnet.id
  }
}

output "private_subnets_info" {
  description = "Detailed information about private subnets"
  value = [
    for subnet in aws_subnet.private : {
      id                = subnet.id
      cidr_block        = subnet.cidr_block
      availability_zone = subnet.availability_zone
      ipv6_cidr_block   = subnet.ipv6_cidr_block
    }
  ]
}

################################################################################
# Database Subnet Outputs
################################################################################

output "database_subnet_ids" {
  description = "List of IDs of database subnets"
  value       = aws_subnet.database[*].id
}

output "database_subnet_cidr_blocks" {
  description = "List of CIDR blocks of database subnets"
  value       = aws_subnet.database[*].cidr_block
}

output "database_subnets_by_az" {
  description = "Map of database subnet IDs by availability zone"
  value = {
    for subnet in aws_subnet.database : subnet.availability_zone => subnet.id
  }
}

output "database_subnets_info" {
  description = "Detailed information about database subnets"
  value = [
    for subnet in aws_subnet.database : {
      id                = subnet.id
      cidr_block        = subnet.cidr_block
      availability_zone = subnet.availability_zone
      ipv6_cidr_block   = subnet.ipv6_cidr_block
    }
  ]
}

output "db_subnet_group_id" {
  description = "The ID of the database subnet group"
  value       = try(aws_db_subnet_group.main[0].id, null)
}

output "db_subnet_group_arn" {
  description = "The ARN of the database subnet group"
  value       = try(aws_db_subnet_group.main[0].arn, null)
}

output "db_subnet_group_name" {
  description = "The name of the database subnet group"
  value       = try(aws_db_subnet_group.main[0].name, null)
}

################################################################################
# Public Route Table Outputs
################################################################################

output "public_route_table_id" {
  description = "The ID of the public route table"
  value       = aws_route_table.public.id
}

output "public_route_table_arn" {
  description = "The ARN of the public route table"
  value       = aws_route_table.public.arn
}

################################################################################
# Private Route Table Outputs
################################################################################

output "private_route_table_ids" {
  description = "List of IDs of private route tables"
  value       = aws_route_table.private[*].id
}

output "private_route_table_arns" {
  description = "List of ARNs of private route tables"
  value       = aws_route_table.private[*].arn
}

################################################################################
# Database Route Table Outputs
################################################################################

output "database_route_table_id" {
  description = "The ID of the database route table"
  value       = try(aws_route_table.database[0].id, null)
}

output "database_route_table_arn" {
  description = "The ARN of the database route table"
  value       = try(aws_route_table.database[0].arn, null)
}

################################################################################
# NAT Gateway Outputs
################################################################################

output "nat_gateway_ids" {
  description = "List of NAT Gateway IDs"
  value       = aws_nat_gateway.main[*].id
}

output "nat_gateway_public_ips" {
  description = "List of public IP addresses of NAT Gateways"
  value       = aws_nat_gateway.main[*].public_ip
}

output "nat_gateway_private_ips" {
  description = "List of private IP addresses of NAT Gateways"
  value       = aws_nat_gateway.main[*].private_ip
}

output "nat_gateway_subnet_ids" {
  description = "List of subnet IDs where NAT Gateways are deployed"
  value       = aws_nat_gateway.main[*].subnet_id
}

output "nat_gateway_info" {
  description = "Detailed information about NAT Gateways"
  value = [
    for ng in aws_nat_gateway.main : {
      id          = ng.id
      public_ip   = ng.public_ip
      private_ip  = ng.private_ip
      subnet_id   = ng.subnet_id
      alloc_id    = ng.allocation_id
    }
  ]
}

################################################################################
# Elastic IP Outputs
################################################################################

output "eip_ids" {
  description = "List of Elastic IP IDs for NAT Gateways"
  value       = aws_eip.nat[*].id
}

output "eip_addresses" {
  description = "List of Elastic IP addresses for NAT Gateways"
  value       = aws_eip.nat[*].public_ip
}

output "nat_gateway_eips" {
  description = "Map of NAT Gateway IDs to their Elastic IPs"
  value = {
    for ng in aws_nat_gateway.main : ng.id => ng.public_ip
  }
}

################################################################################
# VPN Gateway Outputs
################################################################################

output "vpn_gateway_id" {
  description = "The ID of the VPN Gateway"
  value       = try(aws_vpn_gateway.main[0].id, null)
}

output "vpn_gateway_arn" {
  description = "The ARN of the VPN Gateway"
  value       = try(aws_vpn_gateway.main[0].arn, null)
}

output "vpn_gateway_asn" {
  description = "The ASN of the VPN Gateway"
  value       = try(aws_vpn_gateway.main[0].amazon_side_asn, null)
}

################################################################################
# VPC Flow Logs Outputs
################################################################################

output "vpc_flow_logs_cloudwatch_log_group_name" {
  description = "The name of the CloudWatch Logs group for VPC Flow Logs"
  value       = try(aws_cloudwatch_log_group.vpc_flow_logs[0].name, null)
}

output "vpc_flow_logs_cloudwatch_log_group_arn" {
  description = "The ARN of the CloudWatch Logs group for VPC Flow Logs"
  value       = try(aws_cloudwatch_log_group.vpc_flow_logs[0].arn, null)
}

output "vpc_flow_logs_cloudwatch_id" {
  description = "The ID of the VPC Flow Logs to CloudWatch"
  value       = try(aws_flow_log.cloudwatch[0].id, null)
}

output "vpc_flow_logs_s3_bucket_id" {
  description = "The ID of the S3 bucket for VPC Flow Logs"
  value       = try(aws_s3_bucket.vpc_flow_logs[0].id, null)
}

output "vpc_flow_logs_s3_bucket_arn" {
  description = "The ARN of the S3 bucket for VPC Flow Logs"
  value       = try(aws_s3_bucket.vpc_flow_logs[0].arn, null)
}

output "vpc_flow_logs_s3_id" {
  description = "The ID of the VPC Flow Logs to S3"
  value       = try(aws_flow_log.s3[0].id, null)
}

################################################################################
# Summary Outputs
################################################################################

output "vpc_summary" {
  description = "Summary of the VPC configuration"
  value = {
    vpc_id                    = aws_vpc.main.id
    vpc_cidr_block            = aws_vpc.main.cidr_block
    vpc_ipv6_cidr_block       = try(aws_vpc_ipv6_cidr_block_association.main[0].ipv6_cidr_block, null)
    availability_zones        = var.azs
    public_subnet_count       = length(aws_subnet.public)
    private_subnet_count      = length(aws_subnet.private)
    database_subnet_count     = length(aws_subnet.database)
    nat_gateways_enabled      = var.enable_nat_gateway
    nat_gateway_count         = length(aws_nat_gateway.main)
    vpn_gateway_enabled       = var.enable_vpn_gateway
    flow_logs_enabled         = var.enable_flow_logs
    flow_logs_destination     = var.flow_logs_destination_type
    internet_gateway_id       = aws_internet_gateway.main.id
    public_route_table_id     = aws_route_table.public.id
    private_route_table_ids   = aws_route_table.private[*].id
    database_route_table_id   = try(aws_route_table.database[0].id, null)
  }
}
