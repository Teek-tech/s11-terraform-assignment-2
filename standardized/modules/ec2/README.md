# EC2 Terraform Module

This module provisions EC2 instances on AWS, handling creating complex configurations such as Spot instances, EBS volumes, and security groups. It is designed to allow creating one or multiple instances of the same configuration.

## Features

*   **Instance Management**: Create one or more instances with the same configuration.
*   **Storage**: Configure Root volume and attach additional EBS volumes.
*   **Networking**: Assign Elastic IPs, configure Network Interfaces, and manage Public/Private IP association.
*   **Security**: Create a default Security Group or attach existing ones.
*   **Monitoring**: Enable CloudWatch monitoring and create default alarms (Status Check Failed).
*   **Credit Specification**: Configure T2/T3/T4g unlimited/standard credit specifications.
*   **Scheduling**: Tags for instance start/stop scheduling (integration with Instance Scheduler).
*   **Metadata**: Secure IMDSv2 configuration options.

## Usage

### Basic Usage

```hcl
module "ec2_instance" {
  source = "../modules/ec2"

  name           = "app-server"
  instance_count = 2
  
  ami           = "ami-0abcdef1234567890" // Amazon Linux 2
  instance_type = "t3.micro"
  subnet_id     = "subnet-0123456789"
  
  vpc_security_group_ids = ["sg-12345678"]
  
  tags = {
    Environment = "dev"
  }
}
```

### Advanced Usage with EBS Volumes and User Data

```hcl
module "ec2_database" {
  source = "../modules/ec2"

  name = "db-server"
  
  ami           = "ami-0abcdef1234567890"
  instance_type = "m5.large"
  subnet_id     = module.vpc.private_subnets[0]
  key_name      = "my-key-pair"
  
  # Root Volume
  root_volume_size = 50
  root_volume_type = "gp3"
  root_volume_encrypted = true

  # Additional EBS Volumes
  ebs_volumes = [
    {
      device_name = "/dev/sdf"
      volume_size = 100
      volume_type = "gp3"
      encrypted   = true
    }
  ]

  # User Data
  user_data = <<-EOF
              #!/bin/bash
              echo "Hello World" > /index.html
              EOF
              
  monitoring = true
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `name` | Name prefix for resources | `string` | n/a | yes |
| `environment` | Environment name (e.g., dev, prod) | `string` | n/a | yes |
| `instance_count` | Number of instances to launch | `number` | `1` | no |
| `ami` | AMI ID for the instance | `string` | n/a | yes |
| `instance_type` | The type of instance to start | `string` | `"t3.micro"` | no |
| `subnet_id` | The VPC Subnet ID to launch in | `string` | n/a | yes |
| `availability_zone` | AZ to start the instance in | `string` | `""` | no |
| `key_name` | Key name of the Key Pair to use for the instance | `string` | `""` | no |
| `monitoring` | If true, the launched EC2 instance will have detailed monitoring enabled | `bool` | `false` | no |
| `associate_public_ip_address` | Associate a public IP address with an instance in a VPC | `bool` | `false` | no |
| `eip_id` | ID of an existing EIP to associate | `string` | `""` | no |
| `security_group_ids` | A list of security group IDs to associate with | `list(string)` | `[]` | no |
| `root_volume_size` | Size of the root volume in GB | `number` | `20` | no |
| `root_volume_type` | Type of root volume (gp2, gp3, io1, etc) | `string` | `"gp2"` | no |
| `root_volume_encrypted` | Encrypt the root volume | `bool` | `true` | no |
| `ebs_volumes` | List of additional EBS volumes to attach | `list(object)` | `[]` | no |
| `user_data` | The user data to provide when launching the instance | `string` | `""` | no |
| `iam_instance_profile` | IAM Instance Profile to launch the instance with | `string` | `""` | no |
| `disable_api_termination` | If true, enables EC2 Instance Termination Protection | `bool` | `false` | no |
| `enable_instance_scheduler` | Enable EC2 Instance Scheduler tags | `bool` | `false` | no |
| `tags` | A mapping of tags to assign to the resource | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| `instance_ids` | List of IDs of instances |
| `instance_arns` | List of ARNs of instances |
| `instance_public_ips` | List of public IP addresses assigned to the instances |
| `instance_private_ips` | List of private IP addresses assigned to the instances |
| `eip_ids` | List of Elastic IP IDs created |
| `eip_addresses` | List of Elastic IP addresses created |
| `primary_eni_id` | primary network interface ID |
| `root_block_device_id` | Volume IDs of root block devices |
| `ebs_volume_ids` | List of IDs of additional EBS volumes |
| `security_group_id` | ID of the created default security group |

## Requirements

| Name | Version |
|------|---------|
| `terraform` | `>= 1.0` |
| `aws` | `>= 5.0` |
