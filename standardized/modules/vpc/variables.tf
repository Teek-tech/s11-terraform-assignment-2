# Naming convention
# Used as a prefix for all AWS resources created by this module (VPC, subnets, route tables, etc.)
# Helps with resource identification and organization
variable "name" {
  description = "Name to be used on all resources as prefix"
  type        = string
}

# Primary VPC CIDR block
# Defines the IP address range for the entire VPC
# Default /16 allows for 65,536 IP addresses
# Ensure this doesn't overlap with other networks (on-premises, peered VPCs, etc.)
variable "cidr_block" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

# Additional CIDR blocks for VPC expansion
# Useful when the primary CIDR block is exhausted or for VPC peering scenarios
# Can be added without recreating the VPC
variable "secondary_cidr_blocks" {
  description = "List of secondary CIDR blocks to associate with the VPC"
  type        = list(string)
  default     = []
}

# Instance tenancy type for the VPC
# - 'default': Shared hardware (cost-effective)
# - 'dedicated': Dedicated hardware for instances (compliance/licensing requirements)
# - 'host': Bring Your Own License (BYOL) model
# Cannot be changed after VPC creation
variable "instance_tenancy" {
  description = "Tenancy of instances launched in the VPC"
  type        = string
  default     = "default"
  validation {
    condition     = contains(["default", "dedicated", "host"], var.instance_tenancy)
    error_message = "Instance tenancy must be 'default', 'dedicated', or 'host'."
  }
}

# Availability zones to span the infrastructure across
# Required: Must match the AWS region
# Example: ["us-east-1a", "us-east-1b", "us-east-1c"]
# More AZs = higher availability but increased latency and cost
variable "azs" {
  description = "List of availability zones"
  type        = list(string)
}

# Public subnet CIDR blocks
# Public subnets have direct internet access via Internet Gateway
# Suitable for web servers, NAT gateways, load balancers
# Count must match the number of AZs or be a subset
variable "public_subnets" {
  description = "List of public subnet CIDR blocks" 
  type        = list(string)
  default     = []
}

# Private subnet CIDR blocks
# Private subnets don't have direct internet access
# Internet access via NAT Gateway (outbound only) when enabled
# Suitable for application servers, databases, backend services
variable "private_subnets" {
  description = "List of private subnet CIDR blocks"
  type        = list(string)
  default     = []
}

# Database subnet CIDR blocks
# Private subnets dedicated for RDS, ElastiCache, and other data services
# Typically most restrictive security rules
# Should span multiple AZs for RDS Multi-AZ deployments
variable "database_subnets" {
  description = "List of database subnet CIDR blocks"
  type        = list(string)
  default     = []
}

# Auto-assign public IPs to instances in public subnets
# When true, instances launched without explicit public IP get one automatically
# Simplifies management but ensure security groups are correctly configured
# Can be overridden at instance level
variable "map_public_ip_on_launch" {
  description = "Should be true to enable auto-assigning public IPs on instances launched in public subnets"
  type        = bool
  default     = true
}

# Enable DNS hostname resolution
# Allows instances to have DNS resolvable hostnames
# Required for many AWS services (RDS, ECS, etc.)
# Should be true unless you have specific DNS requirements
variable "enable_dns_hostnames" {
  description = "Enable DNS hostnames in the VPC"
  type        = bool
  default     = true
}

# Enable DNS support in the VPC
# Allows the Amazon-provided DNS server (169.254.169.253) to resolve DNS names
# Must be enabled for proper AWS service connectivity
# Should always be true
variable "enable_dns_support" {
  description = "Enable DNS support in the VPC"
  type        = bool
  default     = true
}

# Enable NAT Gateway for private subnet internet access
# When true, provides outbound internet access to private instances
# NAT Gateway is in public subnets and has associated costs
# Alternative to NAT instances (more reliable, managed service)
variable "enable_nat_gateway" {
  description = "Enable NAT gateway for private subnets"
  type        = bool
  default     = false
}

# Use a single NAT Gateway for all private subnets
# When true: Cost-effective but single point of failure
# When false: One NAT Gateway per AZ (higher availability, higher cost)
# Only applies when enable_nat_gateway is true
variable "single_nat_gateway" {
  description = "Use single NAT gateway for all private subnets"
  type        = bool
  default     = false
}

# Reuse NAT Gateway Elastic IP addresses
# When true: Reuses unused IPs from the pool (cost optimization)
# When false: Always allocates new Elastic IPs
# Elastic IPs have hourly charges when not in use
variable "reuse_nat_ip" {
  description = "Reuse NAT IP addresses from the pool for newly created NAT gateways"
  type        = bool
  default     = true
}

# Route destination for NAT Gateway
# Controls which traffic flows through the NAT Gateway
# 0.0.0.0/0 = all outbound traffic from private subnets
# Can be restricted to specific networks for enhanced security
variable "nat_gateway_destination_cidr_block" {
  description = "Used to pass a custom CIDR block to the NAT Gateway route. If not specified, the default '0.0.0.0/0' is used"
  type        = string
  default     = "0.0.0.0/0"
}

# Enable VPN Gateway for site-to-site connectivity
# Allows secure encrypted connection to on-premises networks
# Required for hybrid cloud architectures
# Associated costs apply when enabled
variable "enable_vpn_gateway" {
  description = "Enable VPN gateway" 
  type        = bool
  default     = false
}

# BGP Autonomous System Number (ASN) for VPN Gateway
# Used in BGP routing advertisements to on-premises networks
# 64512 is in the private ASN range; AWS recommends using it
# Only relevant when enable_vpn_gateway is true
variable "vpn_gateway_amazon_side_asn" {
  description = "The ASN to use for the Amazon side of the VPN gateway"
  type        = number
  default     = 64512
}

# Enable IPv6 support for the VPC
# AWS automatically assigns an IPv6 CIDR block (/56) when enabled
# Useful for future-proofing and certain workloads
# Requires IPv6-compatible subnets and routing rules
variable "enable_ipv6_cidr_block" {
  description = "Enable IPv6 CIDR block association"
  type        = bool
  default     = false
}

# Enable VPC Flow Logs for network traffic analysis
# Logs all accepted and rejected traffic at network interface level
# Essential for security auditing, troubleshooting, and compliance
# Can be sent to CloudWatch Logs, S3, or Kinesis Data Firehose
variable "enable_flow_logs" {
  description = "Enable VPC Flow Logs for network traffic monitoring"
  type        = bool
  default     = false
}

# VPC Flow Logs destination service
# - 'cloud-watch-logs': Real-time monitoring and alerting (higher cost)
# - 's3': Long-term storage and archival (lower cost)
# - 'kinesis-data-firehose': Real-time streaming to multiple destinations
# Only applies when enable_flow_logs is true
variable "flow_logs_destination_type" {
  description = "Type of destination for VPC Flow Logs (CloudWatch Logs, S3, or Kinesis Data Firehose)"
  type        = string
  default     = "cloud-watch-logs"
  validation {
    condition     = contains(["cloud-watch-logs", "s3", "kinesis-data-firehose"], var.flow_logs_destination_type)
    error_message = "Flow logs destination must be 'cloud-watch-logs', 's3', or 'kinesis-data-firehose'."
  }
}

# Common tags for resource organization and billing
# Applied to all VPC resources (VPC, subnets, route tables, gateways, etc.)
# Useful for cost tracking, automation, and resource management
# Example: { Environment = "prod", Team = "platform", CostCenter = "12345" }
variable "tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}