################################################################################
# Instance Outputs
################################################################################

output "instance_ids" {
  description = "List of EC2 instance IDs"
  value       = aws_instance.main[*].id
}

output "instance_arns" {
  description = "List of EC2 instance ARNs"
  value       = aws_instance.main[*].arn
}

output "instance_spot_instance_request_ids" {
  description = "If the instance is a Spot Instance, this is the ID of the Spot Instance Request"
  value       = aws_instance.main[*].spot_instance_request_id
}

output "instance_capacity_reservation_specification" {
  description = "Capacity reservation specification of the instance"
  value       = aws_instance.main[*].capacity_reservation_specification
}

output "instance_state" {
  description = "State of the EC2 instance"
  value       = aws_instance.main[*].instance_state
}





output "instance_cpu_options" {
  description = "CPU options for the instance"
  value       = aws_instance.main[*].cpu_options
}

################################################################################
# Private IP Addresses
################################################################################

output "instance_private_ips" {
  description = "List of private IP addresses of the primary network interface"
  value       = aws_instance.main[*].private_ip
}

output "instance_primary_network_interface_id" {
  description = "ID of the primary network interface"
  value       = aws_instance.main[*].primary_network_interface_id
}



################################################################################
# Public IP Addresses
################################################################################

output "instance_public_ips" {
  description = "List of public IP addresses of the instances"
  value       = aws_instance.main[*].public_ip
}

output "instance_public_dns" {
  description = "Public DNS name assigned to the instance"
  value       = aws_instance.main[*].public_dns
}

################################################################################
# Elastic IP Outputs
################################################################################

output "eip_ids" {
  description = "List of Elastic IP allocation IDs"
  value       = aws_eip.main[*].id
}

output "eip_addresses" {
  description = "List of Elastic IP public addresses"
  value       = aws_eip.main[*].public_ip
}

output "instance_eip_mapping" {
  description = "Map of instance IDs to their Elastic IP addresses"
  value = {
    for idx, eip in aws_eip.main : aws_instance.main[idx].id => eip.public_ip
  }
}

################################################################################
# Security Group Outputs
################################################################################

output "security_group_id" {
  description = "ID of the security group (if created)"
  value       = try(aws_security_group.default[0].id, null)
}

output "security_group_arn" {
  description = "ARN of the security group (if created)"
  value       = try(aws_security_group.default[0].arn, null)
}

output "security_group_name" {
  description = "Name of the security group (if created)"
  value       = try(aws_security_group.default[0].name, null)
}

output "instance_security_group_ids" {
  description = "List of security group IDs associated with the instances"
  value       = aws_instance.main[*].vpc_security_group_ids
}

################################################################################
# Root Volume Outputs
################################################################################

output "root_block_device_id" {
  description = "List of root block device volume IDs"
  value       = aws_instance.main[*].root_block_device[0].volume_id
}

output "root_block_device_info" {
  description = "Detailed information about root block devices"
  value = [
    for instance in aws_instance.main : {
      volume_id           = instance.root_block_device[0].volume_id
      volume_size         = instance.root_block_device[0].volume_size
      volume_type         = instance.root_block_device[0].volume_type
      delete_on_termination = instance.root_block_device[0].delete_on_termination
      encrypted           = instance.root_block_device[0].encrypted
    }
  ]
}

################################################################################
# EBS Volume Outputs
################################################################################

output "ebs_volume_ids" {
  description = "List of additional EBS volume IDs"
  value       = aws_ebs_volume.additional[*].id
}

output "ebs_volume_arns" {
  description = "List of additional EBS volume ARNs"
  value       = aws_ebs_volume.additional[*].arn
}

output "ebs_volume_attachment_ids" {
  description = "List of volume attachment IDs"
  value       = aws_volume_attachment.additional[*].id
}

output "ebs_volumes_by_instance" {
  description = "Map of instance IDs to their attached EBS volume IDs"
  value = {
    for instance in aws_instance.main : instance.id => [
      for vol_attach in aws_volume_attachment.additional :
      vol_attach.volume_id
      if vol_attach.instance_id == instance.id
    ]
  }
}

################################################################################
# Network Interface Outputs
################################################################################

output "primary_eni_id" {
  description = "ID of the primary network interface"
  value       = aws_instance.main[*].primary_network_interface_id
}

output "primary_eni_private_ip" {
  description = "Private IP of the primary network interface"
  value       = aws_instance.main[*].primary_network_interface_id
}

output "additional_eni_ids" {
  description = "IDs of additional network interfaces"
  value       = aws_network_interface.additional[*].id
}

# output "secondary_private_ip_addresses" {
#   description = "List of secondary private IP addresses assigned"
#   value       = aws_network_interface_secondary_private_ip_address.secondary[*].private_ip_address
# }

# output "secondary_ipv6_addresses" {
#   description = "List of secondary IPv6 addresses assigned"
#   value       = aws_network_interface_ipv6_address.secondary[*].ipv6_address
# }

################################################################################
# VPC and Subnet Outputs
################################################################################

output "instance_vpc_id" {
  description = "VPC ID of the instance"
  value       = data.aws_vpc.selected.id
}

output "instance_subnet_id" {
  description = "Subnet ID of the instances"
  value       = aws_instance.main[*].subnet_id
}

output "instance_availability_zone" {
  description = "Availability zones of the instances"
  value       = aws_instance.main[*].availability_zone
}

################################################################################
# Metadata and Configuration Outputs
################################################################################

output "instance_key_name" {
  description = "Key pair name used for instances"
  value       = aws_instance.main[*].key_name
}

output "instance_iam_instance_profile" {
  description = "IAM instance profile associated with instances"
  value       = aws_instance.main[*].iam_instance_profile
}

output "instance_tenancy" {
  description = "Tenancy of the instances"
  value       = aws_instance.main[*].tenancy
}

output "instance_monitoring_enabled" {
  description = "Whether detailed monitoring is enabled"
  value       = aws_instance.main[*].monitoring
}

output "instance_ebs_optimized" {
  description = "Whether EBS optimization is enabled"
  value       = aws_instance.main[*].ebs_optimized
}

output "instance_credit_specification" {
  description = "Credit specification for burstable instances"
  value       = aws_instance.main[*].credit_specification
}

output "instance_metadata_options" {
  description = "Metadata options configuration"
  value       = aws_instance.main[*].metadata_options
}

output "instance_maintenance_options" {
  description = "Maintenance options configuration"
  value       = aws_instance.main[*].maintenance_options
}

################################################################################
# CloudWatch Outputs
################################################################################

output "cloudwatch_alarm_ids" {
  description = "IDs of CloudWatch status check alarms"
  value       = aws_cloudwatch_metric_alarm.status_check_failed[*].id
}

output "cloudwatch_alarm_arns" {
  description = "ARNs of CloudWatch status check alarms"
  value       = aws_cloudwatch_metric_alarm.status_check_failed[*].arn
}

output "cloudwatch_log_group_name" {
  description = "Name of the CloudWatch Logs group (if created)"
  value       = try(aws_cloudwatch_log_group.instance_logs[0].name, null)
}

output "cloudwatch_log_group_arn" {
  description = "ARN of the CloudWatch Logs group (if created)"
  value       = try(aws_cloudwatch_log_group.instance_logs[0].arn, null)
}

################################################################################
# Tag Outputs
################################################################################

output "instance_tags" {
  description = "Tags applied to the instances"
  value       = aws_instance.main[*].tags
}

output "root_volume_tags" {
  description = "Tags applied to root volumes"
  value = {
    for tag in aws_ec2_tag.root_volume : tag.resource_id => {
      "${tag.key}" = tag.value
    }
  }
}

output "primary_eni_tags" {
  description = "Tags applied to primary ENIs"
  value = {
    for tag in aws_ec2_tag.primary_eni : tag.resource_id => {
      "${tag.key}" = tag.value
    }
  }
}

################################################################################
# Summary Output
################################################################################

output "instances_summary" {
  description = "Comprehensive summary of all EC2 instances"
  value = [
    for idx, instance in aws_instance.main : {
      id                     = instance.id
      arn                    = instance.arn
      instance_type          = instance.instance_type
      ami                    = instance.ami
      state                  = instance.instance_state
      private_ip             = instance.private_ip
      public_ip              = instance.public_ip
      public_dns             = instance.public_dns
      subnet_id              = instance.subnet_id
      vpc_id                 = data.aws_vpc.selected.id
      availability_zone      = instance.availability_zone
      security_groups        = instance.vpc_security_group_ids
      key_name               = instance.key_name
      iam_instance_profile   = instance.iam_instance_profile
      tenancy                = instance.tenancy
      monitoring             = instance.monitoring
      ebs_optimized          = instance.ebs_optimized
      eip                    = try(aws_eip.main[idx].public_ip, null)
      root_volume_id         = instance.root_block_device[0].volume_id
      root_volume_size       = instance.root_block_device[0].volume_size
      root_volume_type       = instance.root_block_device[0].volume_type
      tags                   = instance.tags
    }
  ]
}

################################################################################
# Connection Information
################################################################################

output "instance_connection_strings" {
  description = "Connection strings for SSH access (if public IP available)"
  value = {
    for idx, instance in aws_instance.main :
    instance.id => instance.public_ip != null ? "ssh -i ~/.ssh/sshLinux.pem ec2-user@${instance.public_ip}" : "Instance has no public IP"
  }
}

output "instance_details" {
  description = "Detailed information for all instances"
  value = {
    instance_count             = length(aws_instance.main)
    total_instances_created    = var.instance_count
    instance_type              = var.instance_type
    security_group_ids         = var.security_group_ids
    default_security_group_id  = try(aws_security_group.default[0].id, null)
    total_ebs_volumes_attached = length(aws_ebs_volume.additional)
    total_eips_allocated       = length(aws_eip.main)
  }
}
