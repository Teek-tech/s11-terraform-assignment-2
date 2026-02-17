################################################################################
# VPC
# STUDY: Terrafrom checks the return of count if available before attempting to create the resource, preventing unnecessary API calls when the resource is not needed
################################################################################

# Create the main VPC resource with the specified CIDR block
resource "aws_vpc" "main" {
  cidr_block           = var.cidr_block
  instance_tenancy     = var.instance_tenancy
  enable_dns_hostnames = var.enable_dns_hostnames
  enable_dns_support   = var.enable_dns_support

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-vpc"
    }
  )
}

# Add secondary CIDR blocks to the VPC if provided
# Useful for VPC expansion without recreating the VPC
# STUDY: Terraform first checks if the secondary CIDR block is already associated before attempting to add it, preventing unnecessary changes
resource "aws_vpc_ipv4_cidr_block_association" "secondary" {
  count       = length(var.secondary_cidr_blocks)
  vpc_id      = aws_vpc.main.id
  cidr_block  = var.secondary_cidr_blocks[count.index]

  depends_on = [aws_vpc.main]
}

# Enable IPv6 support if requested
# AWS automatically assigns an IPv6 CIDR block (/56)
resource "aws_vpc_ipv6_cidr_block_association" "main" {
  count  = var.enable_ipv6_cidr_block ? 1 : 0
  vpc_id = aws_vpc.main.id
}
################################################################################
# Internet Gateway
################################################################################

# Create Internet Gateway for public subnet internet access
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-igw"
    }
  )

  depends_on = [aws_vpc.main]
}

################################################################################
# Public Subnets
################################################################################

# Create public subnets across multiple availability zones
# The count here determines how many public subnets are created based on the length of the public_subnets variable, allowing for dynamic scaling of subnets as needed
resource "aws_subnet" "public" {
  count                           = length(var.public_subnets)
  vpc_id                          = aws_vpc.main.id
  cidr_block                      = var.public_subnets[count.index]
  availability_zone               = var.azs[count.index % length(var.azs)]
  map_public_ip_on_launch         = var.map_public_ip_on_launch
  assign_ipv6_address_on_creation = var.enable_ipv6_cidr_block

# The ipv6_cidr_block is calculated using the cidrsubnet function, which takes the base IPv6 CIDR block associated with the VPC and creates a new subnet CIDR block by incrementing the subnet index. This allows for automatic generation of IPv6 subnet CIDR blocks that correspond to the public subnets being created, ensuring proper IPv6 addressing if enabled.
# Terraform checks if IPv6 CIDR block association exists and only attempts to calculate and assign the IPv6 CIDR block if IPv6 is enabled, preventing unnecessary operations when IPv6 is not in use.
# The count.index + 1 is used to ensure that the first public subnet gets a unique IPv6 CIDR block, and subsequent subnets get incremented blocks based on their index.
# The use of count.index allows for dynamic scaling of public subnets while maintaining proper IPv6 addressing without manual intervention.
# This approach ensures that IPv6 subnet CIDR blocks are only calculated and assigned when necessary, optimizing the resource creation process and avoiding unnecessary API calls to AWS when IPv6 is not enabled.
# The modulo operation with the length of availability zones ensures that subnets are distributed across the specified AZs in a round-robin fashion, providing high availability and fault tolerance for resources deployed in these subnets.
  ipv6_cidr_block = var.enable_ipv6_cidr_block ? cidrsubnet(
    aws_vpc_ipv6_cidr_block_association.main[0].ipv6_cidr_block,
    8,
    count.index + 1
  ) : null

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-public-subnet-${count.index + 1}"
      Type = "Public"
    }
  )

  depends_on = [aws_vpc.main]
}

################################################################################
# Private Subnets
################################################################################

# Create private subnets across multiple availability zones
# count.index + 100: The addition of 100 to the count index is an arbitrary offset to ensure that the IPv6 CIDR blocks assigned to private subnets do not overlap with those assigned to public subnets. This creates a clear separation between the two types of subnets in the IPv6 address space, allowing for better organization and management of network resources. By using a different range for private subnets, it also helps prevent potential conflicts and makes it easier to identify subnet types based on their CIDR blocks.
# var.azs[count.index % length(var.azs)]: This expression ensures that private subnets are distributed across the specified availability zones in a round-robin fashion. The count.index represents the current index of the subnet being created, and by taking the modulo with the length of the availability zones list, it allows for cycling through the AZs as new subnets are created. This approach provides high availability and fault tolerance for resources deployed in private subnets by ensuring they are spread across multiple AZs, reducing the risk of downtime due to an AZ failure.
resource "aws_subnet" "private" {
  count                           = length(var.private_subnets)
  vpc_id                          = aws_vpc.main.id
  cidr_block                      = var.private_subnets[count.index]
  availability_zone               = var.azs[count.index % length(var.azs)]
  assign_ipv6_address_on_creation = var.enable_ipv6_cidr_block

  ipv6_cidr_block = var.enable_ipv6_cidr_block ? cidrsubnet(
    aws_vpc_ipv6_cidr_block_association.main[0].ipv6_cidr_block,
    8,
    count.index + 100
  ) : null

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-private-subnet-${count.index + 1}"
      Type = "Private"
    }
  )

  depends_on = [aws_vpc.main]
}

################################################################################
# Database Subnets
################################################################################

# Create database subnets across multiple availability zones
# Database subnets should span at least 2 AZs for RDS Multi-AZ deployments
resource "aws_subnet" "database" {
  count                           = length(var.database_subnets)
  vpc_id                          = aws_vpc.main.id
  cidr_block                      = var.database_subnets[count.index]
  availability_zone               = var.azs[count.index % length(var.azs)]
  assign_ipv6_address_on_creation = var.enable_ipv6_cidr_block

  ipv6_cidr_block = var.enable_ipv6_cidr_block ? cidrsubnet(
    aws_vpc_ipv6_cidr_block_association.main[0].ipv6_cidr_block,
    8,
    count.index + 200
  ) : null

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-database-subnet-${count.index + 1}"
      Type = "Database"
    }
  )

  depends_on = [aws_vpc.main]
}

################################################################################
# DB Subnet Group
################################################################################

# Create RDS DB Subnet Group for database deployments across multiple AZs
# DB Subnet Group allows RDS to know which subnets to use for Multi-AZ deployments
# The aws_db_subnet_group resource in Terraform is used to create a DB Subnet Group for Amazon RDS (Relational Database Service). A DB Subnet Group is a collection of subnets that you can designate for your RDS instances. When you create an RDS instance, you specify a DB Subnet Group, and RDS uses the subnets in that group to determine where to place the database instances. This allows for high availability and fault tolerance by ensuring that database instances are distributed across multiple availability zones (AZs) within the VPC. The DB Subnet Group also helps RDS manage network connectivity and routing for the database instances, ensuring they can communicate with other resources in the VPC while maintaining security and isolation.
resource "aws_db_subnet_group" "main" {
  count           = length(var.database_subnets) > 0 ? 1 : 0
  name            = "${var.name}-db-subnet-group"
  subnet_ids      = aws_subnet.database[*].id
  
  tags = merge(
    var.tags,
    {
      Name = "${var.name}-db-subnet-group"
    }
  )

  depends_on = [aws_subnet.database]
}

################################################################################
# Elastic IPs for NAT Gateways
################################################################################

# Allocate Elastic IPs for NAT Gateways
# Number of EIPs depends on single_nat_gateway setting
resource "aws_eip" "nat" {
  count  = var.enable_nat_gateway ? (var.single_nat_gateway ? 1 : length(var.azs)) : 0
  domain = "vpc"

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-eip-nat-${count.index + 1}"
    }
  )

  depends_on = [aws_internet_gateway.main]
}

################################################################################
# NAT Gateways
################################################################################

# Create NAT Gateway(s) in public subnets for private subnet internet access
# NAT Gateway enables outbound internet access for private instances
# allocation_id = aws_eip.nat[count.index].id: This line associates each NAT Gateway with a corresponding Elastic IP address. The count.index is used to ensure that each NAT Gateway gets a unique Elastic IP from the aws_eip.nat resource, which is crucial for providing consistent outbound internet access for instances in private subnets. By linking the NAT Gateway to an Elastic IP, it allows resources in private subnets to communicate with the internet while keeping their private IP addresses hidden, enhancing security and enabling necessary updates and external communications.
# subnet_id     = aws_subnet.public[count.index].id: This line specifies that each NAT Gateway should be created in a public subnet. The count.index is used to distribute the NAT Gateways across the available public subnets, ensuring that they are placed in different availability zones for high availability and fault tolerance. By placing NAT Gateways in public subnets, it allows them to have direct access to the internet while still providing outbound connectivity for instances in private subnets, which do not have direct internet access. This setup is essential for scenarios where private instances need to access external services or receive updates without exposing them directly to the internet.
resource "aws_nat_gateway" "main" {
  count         = var.enable_nat_gateway ? (var.single_nat_gateway ? 1 : length(var.azs)) : 0
  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.public[count.index].id

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-nat-gateway-${count.index + 1}"
    }
  )

  depends_on = [aws_internet_gateway.main, aws_eip.nat]
}

################################################################################
# Public Route Table
################################################################################

# Create route table for public subnets
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-public-rt"
      Type = "Public"
    }
  )

  depends_on = [aws_vpc.main]
}

# Add route to Internet Gateway for public traffic
resource "aws_route" "public_internet_gateway" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id

  depends_on = [aws_route_table.public, aws_internet_gateway.main]
}

# Add IPv6 route if enabled
resource "aws_route" "public_internet_gateway_ipv6" {
  count                       = var.enable_ipv6_cidr_block ? 1 : 0
  route_table_id              = aws_route_table.public.id
  destination_ipv6_cidr_block = "::/0"
  gateway_id                  = aws_internet_gateway.main.id

  depends_on = [aws_route_table.public, aws_internet_gateway.main]
}

# Associate public subnets with public route table
# why this association is important: Associating public subnets with the public route table is crucial because it ensures that instances launched in those subnets can route traffic to the internet via the Internet Gateway. The public route table contains routes that direct outbound traffic to the Internet Gateway, allowing resources in the public subnets to communicate with external services and receive incoming traffic from the internet. Without this association, instances in the public subnets would not have a defined path to reach the internet, effectively isolating them and preventing them from functioning as intended for public-facing applications or services.
resource "aws_route_table_association" "public" {
  count          = length(var.public_subnets)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id

  depends_on = [aws_route_table.public, aws_subnet.public]
}

################################################################################
# Private Route Tables
################################################################################

# Create route table(s) for private subnets
# When single_nat_gateway is true, all private subnets share one route table
# When false, each AZ gets its own route table for fault isolation
resource "aws_route_table" "private" {
  # If single NAT gateway: create 1 route table for all private subnets
  # If multiple NAT gateways: create one per AZ for better isolation
  count  = length(var.private_subnets) > 0 ? (var.single_nat_gateway || !var.enable_nat_gateway ? 1 : length(var.azs)) : 0
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-private-rt-${count.index + 1}"
      Type = "Private"
    }
  )

  depends_on = [aws_vpc.main]
}

# Add NAT Gateway route for private subnets to reach the internet
resource "aws_route" "private_nat_gateway" {
  count              = var.enable_nat_gateway && length(var.private_subnets) > 0 ? (var.single_nat_gateway ? 1 : length(var.azs)) : 0
  route_table_id     = aws_route_table.private[count.index].id
  destination_cidr_block = var.nat_gateway_destination_cidr_block
  nat_gateway_id     = var.single_nat_gateway ? aws_nat_gateway.main[0].id : aws_nat_gateway.main[count.index].id

  depends_on = [aws_route_table.private, aws_nat_gateway.main]
}

# Associate private subnets with private route tables
resource "aws_route_table_association" "private" {
  count          = length(var.private_subnets)
  subnet_id      = aws_subnet.private[count.index].id
  # Use the same route table for all private subnets if single_nat_gateway is true
  # Otherwise, distribute subnets across multiple route tables by AZ
  route_table_id = var.single_nat_gateway || !var.enable_nat_gateway ? aws_route_table.private[0].id : aws_route_table.private[count.index % length(aws_route_table.private)].id

  depends_on = [aws_route_table.private, aws_subnet.private]
}

################################################################################
# Database Route Table
################################################################################

# Create route table for database subnets
resource "aws_route_table" "database" {
  count  = length(var.database_subnets) > 0 ? 1 : 0
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-database-rt"
      Type = "Database"
    }
  )

  depends_on = [aws_vpc.main]
}

# Add NAT Gateway route for database subnets if NAT gateway is enabled
# This allows databases to access external resources via NAT
resource "aws_route" "database_nat_gateway" {
  count              = var.enable_nat_gateway && length(var.database_subnets) > 0 ? 1 : 0
  route_table_id     = aws_route_table.database[0].id
  destination_cidr_block = var.nat_gateway_destination_cidr_block
  nat_gateway_id     = aws_nat_gateway.main[0].id

  depends_on = [aws_route_table.database, aws_nat_gateway.main]
}

# Associate database subnets with database route table
resource "aws_route_table_association" "database" {
  count          = length(var.database_subnets)
  subnet_id      = aws_subnet.database[count.index].id
  route_table_id = aws_route_table.database[0].id

  depends_on = [aws_route_table.database, aws_subnet.database]
}

################################################################################
# VPN Gateway
################################################################################

# Create Virtual Private Gateway for site-to-site VPN connectivity
# Enables secure encrypted tunnel to on-premises networks
resource "aws_vpn_gateway" "main" {
  count  = var.enable_vpn_gateway ? 1 : 0
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-vpn-gateway"
    }
  )
}

# Enable VPN Gateway route propagation to private route tables
# Automatically adds routes learned via BGP from VPN connection
resource "aws_vpn_gateway_route_propagation" "private" {
  count          = var.enable_vpn_gateway && length(var.private_subnets) > 0 ? length(aws_route_table.private) : 0
  vpn_gateway_id = aws_vpn_gateway.main[0].id
  route_table_id = aws_route_table.private[count.index].id

  depends_on = [aws_vpn_gateway.main, aws_route_table.private]
}

# Enable VPN Gateway route propagation to database route tables
resource "aws_vpn_gateway_route_propagation" "database" {
  count          = var.enable_vpn_gateway && length(var.database_subnets) > 0 ? 1 : 0
  vpn_gateway_id = aws_vpn_gateway.main[0].id
  route_table_id = aws_route_table.database[0].id

  depends_on = [aws_vpn_gateway.main, aws_route_table.database]
}

################################################################################
# VPC Flow Logs
################################################################################

# Create IAM role for VPC Flow Logs to write to CloudWatch or S3
resource "aws_iam_role" "vpc_flow_logs" {
  count = var.enable_flow_logs && var.flow_logs_destination_type == "cloud-watch-logs" ? 1 : 0
  name  = "${var.name}-vpc-flow-logs-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "vpc-flow-logs.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-vpc-flow-logs-role"
    }
  )
}

# Create IAM policy for VPC Flow Logs to write to CloudWatch Logs
resource "aws_iam_role_policy" "vpc_flow_logs" {
  count  = var.enable_flow_logs && var.flow_logs_destination_type == "cloud-watch-logs" ? 1 : 0
  name   = "${var.name}-vpc-flow-logs-policy"
  role   = aws_iam_role.vpc_flow_logs[0].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# Create CloudWatch Logs group for VPC Flow Logs
resource "aws_cloudwatch_log_group" "vpc_flow_logs" {
  count             = var.enable_flow_logs && var.flow_logs_destination_type == "cloud-watch-logs" ? 1 : 0
  name              = "/aws/vpc/flowlogs/${var.name}"
  retention_in_days = 30

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-vpc-flow-logs"
    }
  )
}

# Enable VPC Flow Logs to CloudWatch Logs
resource "aws_flow_log" "cloudwatch" {
  count                   = var.enable_flow_logs && var.flow_logs_destination_type == "cloud-watch-logs" ? 1 : 0
  iam_role_arn            = aws_iam_role.vpc_flow_logs[0].arn
  log_destination         = aws_cloudwatch_log_group.vpc_flow_logs[0].arn
  traffic_type            = "ALL"
  vpc_id                  = aws_vpc.main.id
  log_destination_type    = "cloud-watch-logs"

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-vpc-flow-logs-cw"
    }
  )

  depends_on = [aws_iam_role_policy.vpc_flow_logs]
}

# Enable VPC Flow Logs to S3
resource "aws_flow_log" "s3" {
  count                   = var.enable_flow_logs && var.flow_logs_destination_type == "s3" ? 1 : 0
  iam_role_arn            = aws_iam_role.vpc_flow_logs_s3[0].arn
  log_destination         = "arn:aws:s3:::${aws_s3_bucket.vpc_flow_logs[0].id}/flowlogs/"
  traffic_type            = "ALL"
  vpc_id                  = aws_vpc.main.id
  log_destination_type    = "s3"

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-vpc-flow-logs-s3"
    }
  )

  depends_on = [aws_iam_role_policy.vpc_flow_logs_s3, aws_s3_bucket.vpc_flow_logs]
}

# IAM role for S3 flow logs
resource "aws_iam_role" "vpc_flow_logs_s3" {
  count = var.enable_flow_logs && var.flow_logs_destination_type == "s3" ? 1 : 0
  name  = "${var.name}-vpc-flow-logs-s3-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "vpc-flow-logs.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-vpc-flow-logs-s3-role"
    }
  )
}

# IAM policy for S3 flow logs
resource "aws_iam_role_policy" "vpc_flow_logs_s3" {
  count  = var.enable_flow_logs && var.flow_logs_destination_type == "s3" ? 1 : 0
  name   = "${var.name}-vpc-flow-logs-s3-policy"
  role   = aws_iam_role.vpc_flow_logs_s3[0].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:PutObject",
          "s3:GetBucketVersioning"
        ]
        Effect   = "Allow"
        Resource = [
          aws_s3_bucket.vpc_flow_logs[0].arn,
          "${aws_s3_bucket.vpc_flow_logs[0].arn}/*"
        ]
      }
    ]
  })
}

# S3 bucket for VPC Flow Logs
resource "aws_s3_bucket" "vpc_flow_logs" {
  count  = var.enable_flow_logs && var.flow_logs_destination_type == "s3" ? 1 : 0
  bucket = "${var.name}-vpc-flow-logs-${data.aws_caller_identity.current.account_id}"

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-vpc-flow-logs-bucket"
    }
  )
}

# Block public access to S3 bucket containing flow logs
resource "aws_s3_bucket_public_access_block" "vpc_flow_logs" {
  count  = var.enable_flow_logs && var.flow_logs_destination_type == "s3" ? 1 : 0
  bucket = aws_s3_bucket.vpc_flow_logs[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

################################################################################
# Data Sources
################################################################################

# Get current AWS account ID for resource naming
data "aws_caller_identity" "current" {}
