# VPC Terraform Module

This module provisions a highly available and secure Virtual Private Cloud (VPC) on AWS. It supports public and private subnets, NAT Gateways, Internet Gateways, and comprehensive route table management.

## Features

*   **VPC Creation**: Configurable CIDR block and tenancy.
*   **Subnets**: Automatic calculation and creation of Public, Private, and Database subnets across specified AZs.
*   **Gateways**: Internet Gateway (IGW) for public access and NAT Gateway(s) for private subnet outbound access.
*   **Routing**: Automatic route table configuration for all subnet types.
*   **Flow Logs**: Option to enable VPC Flow Logs to CloudWatch or S3.
*   **VPN**: Option to create a VPN Gateway.
*   **DNS**: Configurable DNS hostnames and support.

## Usage

```hcl
module "vpc" {
  source = "../modules/vpc"

  name = "app-staging-vpc"
  
  # Network Configuration
  cidr_block      = "10.0.0.0/16"
  azs             = ["us-east-1a", "us-east-1b", "us-east-1c"]
  public_subnets  = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  private_subnets = ["10.0.10.0/24", "10.0.11.0/24", "10.0.12.0/24"]
  
  # Gateways
  enable_nat_gateway = true
  single_nat_gateway = true # Set to false for high availability (one per AZ)
  
  # DNS
  enable_dns_hostnames = true
  enable_dns_support   = true

  # Tags
  tags = {
    Environment = "staging"
    Terraform   = "true"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `name` | Name to be used on all resources as prefix | `string` | n/a | yes |
| `cidr_block` | The CIDR block for the VPC | `string` | `"10.0.0.0/16"` | no |
| `azs` | A list of availability zones names or ids in the region | `list(string)` | n/a | yes |
| `public_subnets` | A list of public subnets inside the VPC | `list(string)` | `[]` | no |
| `private_subnets` | A list of private subnets inside the VPC | `list(string)` | `[]` | no |
| `database_subnets` | A list of database subnets | `list(string)` | `[]` | no |
| `secondary_cidr_blocks` | List of secondary CIDR blocks to associate with the VPC | `list(string)` | `[]` | no |
| `instance_tenancy` | A tenancy option for instances launched into the VPC | `string` | `"default"` | no |
| `enable_dns_hostnames` | Should be true to enable DNS hostnames in the VPC | `bool` | `true` | no |
| `enable_dns_support` | Should be true to enable DNS support in the VPC | `bool` | `true` | no |
| `enable_nat_gateway` | Should be true if you want to provision NAT Gateways for each of your private networks | `bool` | `false` | no |
| `single_nat_gateway` | Should be true if you want to provision a single shared NAT Gateway | `bool` | `false` | no |
| `reuse_nat_ip` | Should be true if you want to use existing EIPs for NAT Gateways | `bool` | `true` | no |
| `nat_gateway_destination_cidr_block` | Used to pass a custom CIDR block to the NAT Gateway route | `string` | `"0.0.0.0/0"` | no |
| `enable_vpn_gateway` | Should be true if you want to create a new VPN Gateway resource | `bool` | `false` | no |
| `vpn_gateway_amazon_side_asn` | The ASN for the Amazon side of the VPN gateway | `number` | `64512` | no |
| `enable_ipv6_cidr_block` | Requests an Amazon-provided IPv6 CIDR block with a /56 prefix length | `bool` | `false` | no |
| `enable_flow_logs` | Whether to enable VPC Flow Logs | `bool` | `false` | no |
| `flow_logs_destination_type` | Type of flow log destination (cloud-watch-logs, s3, kinesis-data-firehose) | `string` | `"cloud-watch-logs"` | no |
| `map_public_ip_on_launch` | Should be true to auto-assign public IP on launch | `bool` | `true` | no |
| `tags` | A map of tags to add to all resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| `vpc_id` | The ID of the VPC |
| `vpc_arn` | The ARN of the VPC |
| `vpc_cidr_block` | The CIDR block of the VPC |
| `public_subnet_ids` | List of IDs of public subnets |
| `private_subnet_ids` | List of IDs of private subnets |
| `database_subnet_ids` | List of IDs of database subnets |
| `nat_gateway_ids` | List of NAT Gateway IDs |
| `nat_gateway_public_ips` | List of public Elastic IPs created for AWS NAT Gateway |
| `internet_gateway_id` | The ID of the Internet Gateway |
| `vpn_gateway_id` | The ID of the VPN Gateway |
| `vpc_flow_logs_log_group_arn` | The ARN of the CloudWatch Log Group for VPC Flow Logs |

## Requirements

| Name | Version |
|------|---------|
| `terraform` | `>= 1.0` |
| `aws` | `>= 5.0` |
