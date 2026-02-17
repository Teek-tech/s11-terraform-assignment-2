################################################################################
# Data Sources
################################################################################

# Get current AWS account ID and partition information
data "aws_caller_identity" "current" {}

# Get current AWS region information
data "aws_region" "current" {}

# Get availability zones for the region
data "aws_availability_zones" "available" {
  state = "available"
}

################################################################################
# Local Values
################################################################################

locals {
  # Determine availability zone - use provided or pick first available
  availability_zone = var.availability_zone != "" ? var.availability_zone : data.aws_availability_zones.available.names[0]

  # Merge all tags
  # tags = merge(
  #   var.tags,
  #   var.instance_tags,
  #   {
  #     Name        = var.instance_count > 1 ? "${var.name}-instance-${count.index + 1}" : "${var.name}-instance"
  #     Environment = var.environment
  #   }
  # )

  # User data handling - prefer base64 if provided, otherwise encode the string
  user_data_base64 = var.user_data_base64 != "" ? var.user_data_base64 : (
    var.user_data != "" ? base64encode(var.user_data) : ""
  )

  # Metadata options defaults
  metadata_options = merge(
    {
      http_endpoint               = "enabled"
      http_tokens                 = "optional"
      http_put_response_hop_limit = 1
      instance_metadata_tags      = "enabled"
    },
    var.metadata_options
  )

  # Maintenance options defaults
  maintenance_options = merge(
    {
      auto_recovery = true
    },
    var.maintenance_options
  )

  # Root block device configuration
  root_block_device_config = merge(
    {
      volume_size           = var.root_volume_size
      volume_type           = var.root_volume_type
      iops                  = var.root_volume_type == "gp3" || var.root_volume_type == "io1" || var.root_volume_type == "io2" ? var.root_volume_iops : null
      throughput            = var.root_volume_type == "gp3" ? var.root_volume_throughput : null
      encrypted             = var.root_volume_encrypted
      kms_key_id            = var.root_volume_kms_key_id
      delete_on_termination = var.delete_on_termination
    },
    var.root_block_device
  )
}

################################################################################
# Security Group Creation (if needed)
################################################################################

# Create default security group if none provided
resource "aws_security_group" "default" {
  count       = length(var.security_group_ids) == 0 ? 1 : 0
  name_prefix = "${var.name}-"
  description = "Default security group for ${var.name}"
  vpc_id      = data.aws_vpc.selected.id

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-sg"
    }
  )

  lifecycle {
    create_before_destroy = true
  }
}

# Create ingress rules from variables
resource "aws_security_group_rule" "ingress" {
  count             = length(var.security_group_ids) == 0 ? length(var.ingress_rules) : 0
  type              = "ingress"
  security_group_id = aws_security_group.default[0].id

  from_port                    = var.ingress_rules[count.index].from_port
  to_port                      = var.ingress_rules[count.index].to_port
  protocol                     = var.ingress_rules[count.index].protocol
  cidr_blocks                  = length(var.ingress_rules[count.index].cidr_blocks) > 0 ? var.ingress_rules[count.index].cidr_blocks : null
  source_security_group_id = length(var.ingress_rules[count.index].security_groups) > 0 ? var.ingress_rules[count.index].security_groups[0] : null
  description                  = var.ingress_rules[count.index].description

  depends_on = [aws_security_group.default]
}

# Create egress rules from variables
resource "aws_security_group_rule" "egress" {
  count             = length(var.security_group_ids) == 0 ? length(var.egress_rules) : 0
  type              = "egress"
  security_group_id = aws_security_group.default[0].id

  from_port                    = var.egress_rules[count.index].from_port
  to_port                      = var.egress_rules[count.index].to_port
  protocol                     = var.egress_rules[count.index].protocol
  cidr_blocks                  = length(var.egress_rules[count.index].cidr_blocks) > 0 ? var.egress_rules[count.index].cidr_blocks : null
  source_security_group_id = length(var.egress_rules[count.index].security_groups) > 0 ? var.egress_rules[count.index].security_groups[0] : null
  description                  = var.egress_rules[count.index].description

  depends_on = [aws_security_group.default]
}

# Get VPC information from subnet
data "aws_vpc" "selected" {
  id = data.aws_subnet.selected.vpc_id

  depends_on = [data.aws_subnet.selected]
}

# Get subnet information
data "aws_subnet" "selected" {
  id = var.subnet_id
}

################################################################################
# Elastic IP (if requested)
################################################################################

# Allocate Elastic IP for the instance
resource "aws_eip" "main" {
  count    = var.associate_public_ip_address && var.eip_id == "" ? var.instance_count : 0
  instance = aws_instance.main[count.index].id
  domain   = "vpc"

  tags = merge(
    var.tags,
    {
      Name = var.instance_count > 1 ? "${var.name}-eip-${count.index + 1}" : "${var.name}-eip"
    }
  )

  depends_on = [aws_instance.main]
}

################################################################################
# EC2 Instance
################################################################################

# Create main EC2 instance(s)
resource "aws_instance" "main" {
  count           = var.instance_count
  ami             = var.ami
  instance_type   = var.instance_type
  subnet_id       = var.subnet_id
  key_name        = var.key_name != "" ? var.key_name : null
  tenancy         = var.tenancy
  monitoring      = var.monitoring
  iam_instance_profile = var.iam_instance_profile != "" ? var.iam_instance_profile : null

  # User data configuration
  user_data_base64 = local.user_data_base64

  # Root block device configuration
  root_block_device {
    volume_size           = local.root_block_device_config.volume_size
    volume_type           = local.root_block_device_config.volume_type
    encrypted             = local.root_block_device_config.encrypted
    kms_key_id            = local.root_block_device_config.kms_key_id
    delete_on_termination = local.root_block_device_config.delete_on_termination
  }

  # Security groups configuration
  vpc_security_group_ids = length(var.security_group_ids) > 0 ? var.security_group_ids : aws_security_group.default[*].id

  # Network interface configuration
  associate_public_ip_address = var.associate_public_ip_address
  ipv6_address_count          = var.ipv6_address_count > 0 ? var.ipv6_address_count : null
  source_dest_check           = var.source_dest_check
  ebs_optimized               = var.ebs_optimized

  # Hibernation configuration
  # hibernation_options {
  #   configured = var.hibernation
  # }
  # dynamic "hibernation_options" {
  #   for_each = var.hibernation ? [1] : []
  #   content {
  #     configured = true
  #   }
  # }

  # CPU options configuration
  dynamic "cpu_options" {
    for_each = length(var.cpu_options) > 0 ? [var.cpu_options] : []

    content {
      core_count       = try(cpu_options.value.core_count, null)
      threads_per_core = try(cpu_options.value.threads_per_core, null)
    }
  }

  # Credit specification for burstable instances
  credit_specification {
    cpu_credits = var.credit_specification
  }

  # Metadata options (IMDS configuration)
  metadata_options {
    http_endpoint               = local.metadata_options.http_endpoint
    http_tokens                 = local.metadata_options.http_tokens
    http_put_response_hop_limit = local.metadata_options.http_put_response_hop_limit
    instance_metadata_tags      = local.metadata_options.instance_metadata_tags
  }

  # Maintenance options
  # maintenance_options {
  #   auto_recovery = local.maintenance_options.auto_recovery
  # }

  # Enclave options for sensitive workloads
  enclave_options {
    enabled = var.enclave_options
  }

  # Capacity reservation specification - with target
  dynamic "capacity_reservation_specification" {
    for_each = var.capacity_reservation_specification.capacity_reservation_target_id != "" ? [1] : []

    content {
      capacity_reservation_target {
        capacity_reservation_id = var.capacity_reservation_specification.capacity_reservation_target_id
      }
    }
  }

  # Capacity reservation specification - with preference only
  dynamic "capacity_reservation_specification" {
    for_each = var.capacity_reservation_specification.capacity_reservation_target_id == "" && var.capacity_reservation_specification.capacity_reservation_preference != "none" ? [1] : []

    content {
      capacity_reservation_preference = var.capacity_reservation_specification.capacity_reservation_preference
    }
  }

  # Instance termination behavior
  disable_api_termination = var.disable_api_termination
  instance_initiated_shutdown_behavior = var.instance_initiated_shutdown_behavior

  # Availability zone (if specified)
  availability_zone = var.availability_zone != "" ? var.availability_zone : null

  # Tags
  tags = merge(
    var.tags,
    var.instance_tags,
    {
      Name        = var.instance_count > 1 ? "${var.name}-instance-${count.index + 1}" : "${var.name}-instance"
      Environment = var.environment
    }
  )

  depends_on = [aws_security_group.default]
}

################################################################################
# Additional EBS Volumes
################################################################################

# Create and attach additional EBS volumes
resource "aws_ebs_volume" "additional" {
  count             = var.instance_count * length(var.ebs_volumes)
  availability_zone = aws_instance.main[count.index % var.instance_count].availability_zone
  size              = var.ebs_volumes[floor(count.index / var.instance_count)].volume_size
  type              = var.ebs_volumes[floor(count.index / var.instance_count)].volume_type
  iops              = try(var.ebs_volumes[floor(count.index / var.instance_count)].iops, null)
  throughput        = try(var.ebs_volumes[floor(count.index / var.instance_count)].throughput, null)
  encrypted         = try(var.ebs_volumes[floor(count.index / var.instance_count)].encrypted, true)
  kms_key_id        = try(var.ebs_volumes[floor(count.index / var.instance_count)].kms_key_id, null)

  tags = merge(
    var.tags,
    var.ebs_volume_tags,
    {
      Name = var.instance_count > 1 ? "${var.name}-ebs-vol-${count.index + 1}" : "${var.name}-ebs-vol"
    }
  )

  depends_on = [aws_instance.main]
}

# Attach additional EBS volumes to instances
resource "aws_volume_attachment" "additional" {
  count           = var.instance_count * length(var.ebs_volumes)
  device_name     = var.ebs_volumes[floor(count.index / var.instance_count)].device_name
  volume_id       = aws_ebs_volume.additional[count.index].id
  instance_id     = aws_instance.main[count.index % var.instance_count].id
  force_detach    = true

  depends_on = [aws_ebs_volume.additional]
}

################################################################################
# Network Interface Tags
################################################################################

# Tag root volume
resource "aws_ec2_tag" "root_volume" {
  count       = var.instance_count
  resource_id = aws_instance.main[count.index].root_block_device[0].volume_id
  key         = "Name"
  value       = var.instance_count > 1 ? "${var.name}-root-volume-${count.index + 1}" : "${var.name}-root-volume"

  depends_on = [aws_instance.main]
}

# Tag primary network interface
resource "aws_ec2_tag" "primary_eni" {
  count       = var.instance_count
  resource_id = aws_instance.main[count.index].primary_network_interface_id
  key         = "Name"
  value       = var.instance_count > 1 ? "${var.name}-eni-${count.index + 1}" : "${var.name}-eni"

  depends_on = [aws_instance.main]
}

# Apply additional ENI tags
resource "aws_ec2_tag" "eni_tags" {
  for_each = {
    for idx, tag_key in keys(merge(var.tags, var.eni_tags)) :
    "${join("-", slice(split("-", var.name), 0, 1))}-eni-${idx}" => {
      resource_id = aws_instance.main[0].primary_network_interface_id
      key         = tag_key
      value       = merge(var.tags, var.eni_tags)[tag_key]
    }
  }

  resource_id = each.value.resource_id
  key         = each.value.key
  value       = each.value.value

  depends_on = [aws_instance.main]
}

################################################################################
# CloudWatch Alarms
################################################################################

# Create CloudWatch alarms for instance health
resource "aws_cloudwatch_metric_alarm" "status_check_failed" {
  count           = var.instance_count
  alarm_name      = var.instance_count > 1 ? "${var.name}-status-check-${count.index + 1}" : "${var.name}-status-check"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = "2"
  metric_name     = "StatusCheckFailed"
  namespace       = "AWS/EC2"
  period          = "60"
  statistic       = "Average"
  threshold       = "1"
  alarm_description = "Alarm when instance status check fails"
  treat_missing_data = "notBreaching"

  dimensions = {
    InstanceId = aws_instance.main[count.index].id
  }

  tags = merge(
    var.tags,
    {
      Name = var.instance_count > 1 ? "${var.name}-alarm-${count.index + 1}" : "${var.name}-alarm"
    }
  )

  depends_on = [aws_instance.main]
}

################################################################################
# CloudWatch Monitoring and Logging
################################################################################

# Create CloudWatch log group if specified
resource "aws_cloudwatch_log_group" "instance_logs" {
  count             = var.cloudwatch_log_group_name != "" ? 1 : 0
  name              = var.cloudwatch_log_group_name
  retention_in_days = 7

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-logs"
    }
  )
}

# Create CloudWatch dashboard for monitoring
resource "aws_cloudwatch_dashboard" "instance_dashboard" {
  count          = var.monitoring ? 1 : 0
  dashboard_name = "${var.name}-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type = "metric"
        properties = {
          metrics = [
            ["AWS/EC2", "CPUUtilization", { stat = "Average" }],
            [".", "NetworkIn"],
            [".", "NetworkOut"],
            [".", "DiskReadBytes"],
            [".", "DiskWriteBytes"],
          ]
          period = 300
          stat   = "Average"
          region = data.aws_region.current.name
          title  = "${var.name} - EC2 Metrics"
        }
      }
    ]
  })

  depends_on = [aws_instance.main]
}

################################################################################
# Instance Scheduler Tags
################################################################################

# Tag instances for scheduling if enabled
resource "aws_ec2_tag" "scheduler_start" {
  count       = var.enable_instance_scheduler && var.scheduler_start_time != "" ? var.instance_count : 0
  resource_id = aws_instance.main[count.index].id
  key         = "SchedulerStartTime"
  value       = var.scheduler_start_time

  depends_on = [aws_instance.main]
}

resource "aws_ec2_tag" "scheduler_stop" {
  count       = var.enable_instance_scheduler && var.scheduler_stop_time != "" ? var.instance_count : 0
  resource_id = aws_instance.main[count.index].id
  key         = "SchedulerStopTime"
  value       = var.scheduler_stop_time

  depends_on = [aws_instance.main]
}

resource "aws_ec2_tag" "scheduler_enabled" {
  count       = var.enable_instance_scheduler ? var.instance_count : 0
  resource_id = aws_instance.main[count.index].id
  key         = "SchedulerEnabled"
  value       = "true"

  depends_on = [aws_instance.main]
}

################################################################################
# Elastic IP Association (if using existing EIP)
################################################################################

# Associate existing Elastic IP if provided
resource "aws_eip_association" "existing" {
  count         = var.eip_id != "" ? var.instance_count : 0
  instance_id   = aws_instance.main[count.index].id
  allocation_id = var.eip_id

  depends_on = [aws_instance.main]
}

################################################################################
# Network Interface Attachment (advanced networking)
################################################################################

# Attach additional network interfaces if specified
resource "aws_network_interface" "additional" {
  count           = length(var.network_interfaces)
  subnet_id       = var.network_interfaces[count.index].subnet_id
  private_ips     = var.network_interfaces[count.index].private_ip_address != "" ? [var.network_interfaces[count.index].private_ip_address] : []
  security_groups = length(var.network_interfaces[count.index].security_groups) > 0 ? var.network_interfaces[count.index].security_groups : null

  tags = merge(
    var.tags,
    var.eni_tags,
    {
      Name = "${var.name}-additional-eni-${count.index + 1}"
    }
  )
}

# Attach additional network interfaces to first instance
resource "aws_network_interface_attachment" "additional" {
  count                = length(var.network_interfaces)
  instance_id          = aws_instance.main[0].id
  network_interface_id = aws_network_interface.additional[count.index].id
  device_index         = var.network_interfaces[count.index].device_index

  depends_on = [aws_instance.main]
}
################################################################################
# Secondary Private IP Addresses
################################################################################

# Assign secondary private IP addresses to primary network interface
# resource "aws_network_interface_secondary_private_ip_address" "secondary" {
#   count                    = length(var.secondary_private_ips) > 0 ? length(var.secondary_private_ips) : 0
#   network_interface_id     = aws_instance.main[0].primary_network_interface_id
#   private_ip_address       = var.secondary_private_ips[count.index]

#   depends_on = [aws_instance.main]
# }

################################################################################
# IPv6 Address Assignment
################################################################################

# Assign specific IPv6 addresses if provided
# resource "aws_network_interface_ipv6_address" "secondary" {
#   count                   = length(var.ipv6_addresses) > 0 ? length(var.ipv6_addresses) : 0
#   network_interface_id    = aws_instance.main[0].primary_network_interface_id
#   ipv6_address            = var.ipv6_addresses[count.index]

#   depends_on = [aws_instance.main]
# }