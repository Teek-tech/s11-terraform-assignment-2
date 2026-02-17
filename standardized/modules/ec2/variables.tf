################################################################################
# Naming and Identification
################################################################################

# Naming convention for EC2 instances and related resources
# Used as a prefix for instance names, security groups, and other resources
variable "name" {
  description = "Name to be used on all resources as prefix"
  type        = string
}

# Environment designation (e.g., dev, staging, prod)
# Used for resource identification and cost tracking
variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
}

################################################################################
# Instance Configuration
################################################################################

# Number of EC2 instances to launch
# Useful for launching multiple identical instances
variable "instance_count" {
  description = "Number of EC2 instances to launch"
  type        = number
  default     = 1

  validation {
    condition     = var.instance_count > 0
    error_message = "Instance count must be greater than 0."
  }
}

# EC2 instance type (e.g., t3.micro, t3.small, m5.large)
# Determines vCPUs, memory, and networking performance
# Reference: https://aws.amazon.com/ec2/instance-types/
variable "instance_type" {
  description = "Type of EC2 instance"
  type        = string
  default     = "t3.micro"
}

# Amazon Machine Image (AMI) ID to use
# Can be a specific AMI ID or use data source to look up latest
# Example: ami-0c55b159cbfafe1f0
variable "ami" {
  description = "AMI ID for the instance"
  type        = string
}

# Availability zone for instance placement
# If not specified, AWS will choose one
# Must match the region
variable "availability_zone" {
  description = "Availability zone for the instance"
  type        = string
  default     = ""
}

# Subnet ID where the instance will be launched
# Determines the VPC and availability zone
variable "subnet_id" {
  description = "VPC Subnet ID to launch the instance in"
  type        = string
}

# Tenancy type for instance placement
# - 'default': Shared hardware (most cost-effective)
# - 'dedicated': Dedicated hardware (compliance/licensing)
# - 'host': Bring Your Own License (BYOL)
variable "tenancy" {
  description = "Tenancy of the instance (default, dedicated, or host)"
  type        = string
  default     = "default"

  validation {
    condition     = contains(["default", "dedicated", "host"], var.tenancy)
    error_message = "Tenancy must be 'default', 'dedicated', or 'host'."
  }
}

# Hibernation support (requires compatible instance type and AMI)
# When enabled, instance state is saved to root volume for faster startup
variable "hibernation" {
  description = "Enable hibernation configuration"
  type        = bool
  default     = false
}

# Enable detailed monitoring in CloudWatch
# Collects metrics at 1-minute intervals (additional cost)
# Without this, metrics are collected at 5-minute intervals
variable "monitoring" {
  description = "Enable detailed CloudWatch monitoring"
  type        = bool
  default     = false
}

# Enable Elastic IP for the instance
# Provides a static public IP address
variable "associate_public_ip_address" {
  description = "Associate a public IP address with the instance"
  type        = bool
  default     = false
}

# Elastic IP address to associate with the instance
# Only used if associate_public_ip_address is false but you want to attach an existing EIP
variable "eip_id" {
  description = "Elastic IP ID to associate with the instance"
  type        = string
  default     = ""
}

# Secondary private IP addresses to assign to the primary network interface
# Useful for multi-homed applications or clustering scenarios
variable "secondary_private_ips" {
  description = "List of secondary private IPv4 addresses to assign to the primary network interface"
  type        = list(string)
  default     = []
}

################################################################################
# Storage Configuration
################################################################################

# Root volume size in GB
# Determines the capacity of the root storage device
variable "root_volume_size" {
  description = "Size of the root volume in GB"
  type        = number
  default     = 20

  validation {
    condition     = var.root_volume_size >= 8
    error_message = "Root volume size must be at least 8 GB."
  }
}

# Root volume type
# - 'gp2' or 'gp3': General purpose SSD (standard choice)
# - 'io1' or 'io2': Provisioned IOPS SSD (high I/O workloads)
# - 'st1': Throughput optimized HDD (big data, streaming)
# - 'sc1': Cold HDD (infrequent access)
variable "root_volume_type" {
  description = "Type of root volume (gp2, gp3, io1, io2, st1, sc1)"
  type        = string
  default     = "gp2"

  validation {
    condition     = contains(["gp2", "gp3", "io1", "io2", "st1", "sc1"], var.root_volume_type)
    error_message = "Root volume type must be 'gp2', 'gp3', 'io1', 'io2', 'st1', or 'sc1'."
  }
}

# Root volume throughput (only for gp3)
# Measured in MB/s, range 125-1000
variable "root_volume_throughput" {
  description = "Throughput for gp3 root volume (125-1000 MB/s)"
  type        = number
  default     = 125

  validation {
    condition     = var.root_volume_throughput >= 125 && var.root_volume_throughput <= 1000
    error_message = "Root volume throughput must be between 125 and 1000 MB/s."
  }
}

# Root volume IOPS (for gp3, io1, io2)
# Determines input/output performance
variable "root_volume_iops" {
  description = "IOPS for root volume (for gp3, io1, io2)"
  type        = number
  default     = 3000

  validation {
    condition     = var.root_volume_iops >= 100
    error_message = "Root volume IOPS must be at least 100."
  }
}

# Delete root volume on instance termination
# When true, volume is deleted when instance is terminated
# When false, volume is retained for recovery
variable "delete_on_termination" {
  description = "Delete root volume on instance termination"
  type        = bool
  default     = true
}

# Encrypt root volume using KMS
# Provides encryption at rest for the volume
variable "root_volume_encrypted" {
  description = "Enable EBS encryption for root volume"
  type        = bool
  default     = true
}

# KMS key ID for root volume encryption
# If not specified, AWS managed key is used
variable "root_volume_kms_key_id" {
  description = "KMS key ID for root volume encryption"
  type        = string
  default     = ""
}

# Additional EBS volumes to attach to the instance
# Each volume specifies device name, size, type, IOPS, etc.
variable "ebs_volumes" {
  description = "List of additional EBS volumes to attach"
  type = list(object({
    device_name = string
    volume_size = number
    volume_type = string
    iops        = optional(number, 3000)
    throughput  = optional(number, 125)
    encrypted   = optional(bool, true)
    kms_key_id  = optional(string, "")
  }))
  default = []
}

# Volume store (instance store) configuration
# Ephemeral storage providing high I/O but lost on instance termination
variable "enable_volume_store" {
  description = "Enable instance store volumes"
  type        = bool
  default     = false
}

################################################################################
# Security and Access
################################################################################

# List of security group IDs to attach to the instance
# Controls inbound and outbound network traffic
variable "security_group_ids" {
  description = "List of security group IDs to attach to the instance"
  type        = list(string)
  default     = []
}

# Security group ingress rules (when creating default security group)
# Allows fine-grained control of inbound traffic
variable "ingress_rules" {
  description = "List of ingress rules for the security group"
  type = list(object({
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = optional(list(string), [])
    security_groups = optional(list(string), [])
    description = optional(string, "")
  }))
  default = [
    {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
      description = "Allow all traffic from anywhere"
    }
  ]
}

# Security group egress rules (when creating default security group)
# Allows fine-grained control of outbound traffic
variable "egress_rules" {
  description = "List of egress rules for the security group"
  type = list(object({
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = optional(list(string), [])
    security_groups = optional(list(string), [])
    description = optional(string, "")
  }))
  default = [
    {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
      description = "Allow all outbound traffic"
    }
  ]
}

# EC2 Key Pair name for SSH access
# Must already exist in the AWS account
variable "key_name" {
  description = "Key pair name for EC2 instance SSH access"
  type        = string
  default     = ""
}

# IAM instance profile name
# Grants the instance permissions to access AWS services
variable "iam_instance_profile" {
  description = "IAM instance profile name to attach to the instance"
  type        = string
  default     = ""
}

# User data script to run on instance startup
# Can be bash script or cloud-init configuration
# Base64 encoding is handled automatically
variable "user_data" {
  description = "User data script to run on instance startup"
  type        = string
  default     = ""
}

# User data script encoded in base64
# Use this if you have already base64-encoded your script
variable "user_data_base64" {
  description = "Base64 encoded user data script"
  type        = string
  default     = ""
}

################################################################################
# Scheduling and Lifecycle
################################################################################

# Enable EC2 Instance Scheduler
# Automatically starts/stops instances on a schedule
variable "enable_instance_scheduler" {
  description = "Enable EC2 Instance Scheduler"
  type        = bool
  default     = false
}

# Start time for Instance Scheduler (cron format)
# Example: "0 8 * * MON-FRI" (8 AM on weekdays)
variable "scheduler_start_time" {
  description = "Cron-formatted start time for Instance Scheduler"
  type        = string
  default     = ""
}

# Stop time for Instance Scheduler (cron format)
# Example: "0 18 * * MON-FRI" (6 PM on weekdays)
variable "scheduler_stop_time" {
  description = "Cron-formatted stop time for Instance Scheduler"
  type        = string
  default     = ""
}

# Disable API termination protection
# When false, instance cannot be terminated via API (safety measure)
variable "disable_api_termination" {
  description = "Disable EC2 instance termination via API/Console"
  type        = bool
  default     = false
}

# Shutdown behavior when OS triggers shutdown
# - 'stop': Instance is stopped (default)
# - 'terminate': Instance is terminated
variable "instance_initiated_shutdown_behavior" {
  description = "Shutdown behavior (stop or terminate)"
  type        = string
  default     = "stop"

  validation {
    condition     = contains(["stop", "terminate"], var.instance_initiated_shutdown_behavior)
    error_message = "Shutdown behavior must be 'stop' or 'terminate'."
  }
}

################################################################################
# Networking Configuration
################################################################################

# IPv6 address count for the primary network interface
# Each address takes up quota
variable "ipv6_address_count" {
  description = "Number of IPv6 addresses to associate with the primary network interface"
  type        = number
  default     = 0

  validation {
    condition     = var.ipv6_address_count >= 0
    error_message = "IPv6 address count must be 0 or greater."
  }
}

# Specific IPv6 addresses to assign
# Alternative to ipv6_address_count
variable "ipv6_addresses" {
  description = "Specific IPv6 addresses to assign to the primary network interface"
  type        = list(string)
  default     = []
}

# Enable source/destination check
# Must be disabled for NAT, proxy, or routing instances
variable "source_dest_check" {
  description = "Enable source/destination check on the primary network interface"
  type        = bool
  default     = true
}

# Enable Elastic Network Interfaces (ENI) optimization
# Improves network performance on supported instance types
variable "ebs_optimized" {
  description = "Enable EBS optimization for enhanced performance"
  type        = bool
  default     = false
}

# Network interface specifications for advanced networking
# Allows fine-grained control over network setup
variable "network_interfaces" {
  description = "List of network interface specifications"
  type = list(object({
    device_index         = number
    subnet_id            = string
    security_groups      = optional(list(string), [])
    private_ip_address   = optional(string, "")
    associate_public_ip  = optional(bool, false)
  }))
  default = []
}

################################################################################
# Advanced Features
################################################################################

# Enable Nitro Enclave (for sensitive workloads)
# Provides isolated environment for highly sensitive data
variable "enclave_options" {
  description = "Enable Nitro Enclave for the instance"
  type        = bool
  default     = false
}

# Enable Capacity Reservation targeting
# Reserves compute capacity for on-demand instances
variable "capacity_reservation_specification" {
  description = "Capacity Reservation specifications"
  type = object({
    capacity_reservation_preference = optional(string, "none")
    capacity_reservation_target_id  = optional(string, "")
  })
  default = {}
}

# CPU options for instance
# Allows specification of vCPU count and core count
variable "cpu_options" {
  description = "CPU options for the instance"
  type = object({
    core_count       = optional(number)
    threads_per_core = optional(number)
  })
  default = {}
}

# Credit specifications for burstable instances (t2, t3)
# - 'standard': Earn credits over time
# - 'unlimited': Spend credits when needed (may incur additional charges)
variable "credit_specification" {
  description = "Credit specification for burstable instances"
  type        = string
  default     = "standard"

  validation {
    condition     = contains(["standard", "unlimited"], var.credit_specification)
    error_message = "Credit specification must be 'standard' or 'unlimited'."
  }
}

# Metadata options for EC2 Instance Metadata Service (IMDS)
# Controls access to instance metadata (security best practice)
variable "metadata_options" {
  description = "Metadata options for EC2 Instance Metadata Service"
  type = object({
    http_endpoint               = optional(string, "enabled")
    http_tokens                 = optional(string, "optional")
    http_put_response_hop_limit = optional(number, 1)
    instance_metadata_tags      = optional(string, "enabled")
  })
  default = {}
}

# Maintenance options for the instance
# Controls automatic maintenance behavior
variable "maintenance_options" {
  description = "Maintenance options for the instance"
  type = object({
    auto_recovery = optional(bool, true)
  })
  default = {}
}

# Root block device specifications
# Allows custom configuration of root volume
variable "root_block_device" {
  description = "Root block device specifications"
  type = object({
    volume_size           = optional(number, 20)
    volume_type           = optional(string, "gp2")
    iops                  = optional(number, 3000)
    throughput            = optional(number, 125)
    encrypted             = optional(bool, true)
    kms_key_id            = optional(string, "")
    delete_on_termination = optional(bool, true)
  })
  default = {}
}

################################################################################
# Tagging
################################################################################

# Map of tags to apply to all resources
# Used for resource organization, cost tracking, and automation
# Example: { Environment = "prod", Team = "platform", CostCenter = "12345" }
variable "tags" {
  description = "Map of tags to apply to all resources"
  type        = map(string)
  default     = {}
}

# Additional tags for the instance specifically
# Merged with common tags
variable "instance_tags" {
  description = "Additional tags for the EC2 instance"
  type        = map(string)
  default     = {}
}

# Additional tags for root volume
variable "root_volume_tags" {
  description = "Tags for the root volume"
  type        = map(string)
  default     = {}
}

# Additional tags for EBS volumes
variable "ebs_volume_tags" {
  description = "Tags for additional EBS volumes"
  type        = map(string)
  default     = {}
}

# Additional tags for network interfaces
variable "eni_tags" {
  description = "Tags for network interfaces"
  type        = map(string)
  default     = {}
}

################################################################################
# Monitoring and Logging
################################################################################

# CloudWatch log group for application logs
# Instance sends logs to this log group
variable "cloudwatch_log_group_name" {
  description = "CloudWatch log group name for instance logs"
  type        = string
  default     = ""
}

# CloudWatch metrics to enable
# Controls which custom metrics are published
variable "custom_metrics" {
  description = "List of custom CloudWatch metrics to enable"
  type        = list(string)
  default     = []
}

# Enable CloudWatch agent
# Collects detailed system and application metrics
variable "enable_cloudwatch_agent" {
  description = "Enable CloudWatch agent on the instance"
  type        = bool
  default     = false
}

# CloudWatch agent configuration
# JSON configuration for the agent
variable "cloudwatch_agent_config" {
  description = "CloudWatch agent configuration (JSON)"
  type        = string
  default     = ""
}

################################################################################
# Launch Template Configuration
################################################################################

# Use launch template for advanced configuration
# Allows separation of instance configuration from instance resource
variable "launch_template_id" {
  description = "Launch template ID to use"
  type        = string
  default     = ""
}

# Launch template version to use
# Can be specific version number or $Latest/$Default
variable "launch_template_version" {
  description = "Launch template version ($Latest, $Default, or specific version number)"
  type        = string
  default     = "$Default"
}

# Create launch template inline
# Useful for simple use cases
variable "create_launch_template" {
  description = "Create a launch template for this instance"
  type        = bool
  default     = false
}

# Launch template name
variable "launch_template_name" {
  description = "Name of the launch template"
  type        = string
  default     = ""
}

variable "ec2_key_name" {
  description = "EC2 Key Pair name for SSH access"
  type        = string
  default     = ""
}