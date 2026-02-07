# X11 Terraform AWS Infrastructure

A secure, modular AWS infrastructure deployment using Terraform that demonstrates networking, security, and EC2 connectivity best practices.

## Project Overview

This project automates the provisioning of a multi-tier AWS infrastructure with:
- **Remote state management** using S3 and DynamoDB for state locking
- **VPC networking** with public and private subnets
- **EC2 instances** configured as bastion host and private application server
- **NAT Gateway** for secure outbound internet access from private subnet
- **Independent S3 bucket** for application storage
- **Security groups** implementing principle of least privilege

## Objectives

1. Design and deploy secure AWS infrastructure using Terraform modules
2. Demonstrate networking and security best practices
3. Implement secure EC2 connectivity patterns (bastion host architecture)
4. Validate end-to-end connectivity and NAT Gateway functionality

## Project Structure

```
terraform-aws-infra/
├── .gitignore                          # Git ignore patterns
├── README.md                           # This file
├── TASK.md                             # Assignment requirements
│
├── modules/                            # Reusable Terraform modules
│   ├── backend/                        # State management infrastructure
│   │   ├── main.tf                     # S3 bucket & DynamoDB table
│   │   ├── variables.tf                # Input variables
│   │   └── outputs.tf                  # Output definitions
│   │
│   ├── vpc/                            # VPC networking
│   │   ├── main.tf                     # VPC, subnets, gateways, route tables
│   │   ├── variables.tf                # Input variables
│   │   └── outputs.tf                  # Output definitions
│   │
│   ├── ec2/                            # EC2 instances and security
│   │   ├── main.tf                     # EC2 instances & security groups
│   │   ├── variables.tf                # Input variables
│   │   └── outputs.tf                  # Output definitions
│   │
│   └── s3/                             # S3 storage
│       ├── main.tf                     # S3 bucket configuration
│       ├── variables.tf                # Input variables
│       └── outputs.tf                  # Output definitions
│
└── resources/                          # Environment-specific configurations
    ├── bootstrap/                      # Initial setup (state backend only)
    │   ├── main.tf                     # Terraform config & backend module
    │   ├── variables.tf                # Input variables
    │   ├── outputs.tf                  # Output definitions
    │   └── terraform.tfvars            # Variable values
    │
    ├── sandbox/                        # Development/sandbox environment
    │   ├── main.tf                     # Terraform config & all modules
    │   ├── variables.tf                # Input variables
    │   ├── outputs.tf                  # Output definitions
    │   └── terraform.tfvars            # Variable values
    │
    └── dev/                            # Development environment (placeholder)
```

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                      AWS Region (us-east-1)                 │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌──────────────────────────────────────────────────────┐   │
│  │ VPC (10.0.0.0/16)                                    │   │
│  │                                                       │   │
│  │  ┌─────────────────────────────────────────────────┐ │   │
│  │  │ Public Subnet (10.0.1.0/24)                    │ │   │
│  │  │                                                 │ │   │
│  │  │  ┌──────────────────────────────────────────┐ │ │   │
│  │  │  │ Bastion Host (t3.micro)                 │ │ │   │
│  │  │  │ - Public IP: 54.242.105.229            │ │ │   │
│  │  │  │ - SSH from local IP only               │ │ │   │
│  │  │  └──────────────────────────────────────────┘ │ │   │
│  │  │           ↓                                    │ │   │
│  │  │  ┌──────────────────────────────────────────┐ │ │   │
│  │  │  │ Internet Gateway                        │ │ │   │
│  │  │  └──────────────────────────────────────────┘ │ │   │
│  │  └─────────────────────────────────────────────────┘ │   │
│  │                                                       │   │
│  │  ┌─────────────────────────────────────────────────┐ │   │
│  │  │ Private Subnet (10.0.2.0/24)                   │ │   │
│  │  │                                                 │ │   │
│  │  │  ┌──────────────────────────────────────────┐ │ │   │
│  │  │  │ Private Instance (t3.micro)             │ │ │   │
│  │  │  │ - Private IP: 10.0.2.26                 │ │ │   │
│  │  │  │ - SSH from bastion only                 │ │ │   │
│  │  │  └──────────────────────────────────────────┘ │ │   │
│  │  │           ↓                                    │ │   │
│  │  │  ┌──────────────────────────────────────────┐ │ │   │
│  │  │  │ NAT Gateway (in public subnet)          │ │ │   │
│  │  │  │ - Allows private instance to reach     │ │ │   │
│  │  │  │   internet outbound only               │ │ │   │
│  │  │  └──────────────────────────────────────────┘ │ │   │
│  │  └─────────────────────────────────────────────────┘ │   │
│  │                                                       │   │
│  └──────────────────────────────────────────────────────┘   │
│                                                               │
├─────────────────────────────────────────────────────────────┤
│ S3 Bucket: x11-assignment-independent-bucket                │
├─────────────────────────────────────────────────────────────┤
│ State Backend:                                               │
│  - S3: webforxbucket-terraform-state                        │
│  - DynamoDB: webforxbucket-terraform-lock                   │
└─────────────────────────────────────────────────────────────┘
```

## Modules

### Backend Module
**Location**: `modules/backend/`

Creates infrastructure for Terraform state management:
- **S3 Bucket**: Stores Terraform state files with versioning enabled
- **DynamoDB Table**: Provides state locking to prevent concurrent modifications

**Outputs**:
- `s3_bucket_name`: Name of the S3 state bucket
- `dynamodb_table_name`: Name of the DynamoDB lock table

### VPC Module
**Location**: `modules/vpc/`

Creates networking infrastructure:
- **VPC**: CIDR block 10.0.0.0/16
- **Public Subnet**: CIDR 10.0.1.0/24 with auto-assign public IP
- **Private Subnet**: CIDR 10.0.2.0/24 (isolated from internet)
- **Internet Gateway**: Enables internet access for public subnet
- **NAT Gateway**: Allows private subnet to reach internet (outbound only)
- **Route Tables**:
  - Public: Routes 0.0.0.0/0 to Internet Gateway
  - Private: Routes 0.0.0.0/0 to NAT Gateway

**Outputs**:
- `vpc_id`: VPC identifier
- `public_subnet_id`: Public subnet identifier
- `private_subnet_id`: Private subnet identifier
- `nat_gateway_id`: NAT Gateway identifier

### EC2 Module
**Location**: `modules/ec2/`

Creates EC2 instances and security groups:
- **Bastion Host**: t3.micro in public subnet with public IP
- **Private Instance**: t3.micro in private subnet (no public IP)
- **Security Groups**:
  - Bastion SG: Allows SSH (port 22) from specified local IP only
  - Private SG: Allows SSH (port 22) from bastion host only

**Outputs**:
- `public_instance_public_ip`: Public IP of bastion host
- `private_instance_private_ip`: Private IP of private instance
- `bastion_security_group_id`: Bastion security group ID
- `private_security_group_id`: Private security group ID

### S3 Module
**Location**: `modules/s3/`

Creates S3 bucket for application storage:
- **S3 Bucket**: With versioning enabled
- **Naming**: Uses application name as prefix

**Outputs**:
- `bucket_name`: Name of the S3 bucket

## Prerequisites

1. **AWS Account** with appropriate permissions
2. **Terraform** >= 1.0 installed
3. **AWS CLI** configured with credentials
4. **EC2 Key Pair**: Created in AWS (e.g., `sshLinux`)
5. **SSH Access**: Your machine's IP address in CIDR format

## Deployment

### Step 1: Bootstrap (Create State Backend)

```bash
cd resources/bootstrap
terraform init
terraform plan
terraform apply
```

Note the outputs:
- `s3_bucket_name`: Your state bucket
- `dynamodb_table_name`: Your lock table

### Step 2: Deploy Infrastructure

```bash
cd resources/sandbox
```

Update `terraform.tfvars`:
```hcl
aws_region   = "us-east-1"
app_name     = "x11-assignment"
key_name     = "sshLinux"                    # AWS key pair name (without .pem)
local_ip     = "YOUR.ACTUAL.IP.ADDRESS/32"  # Your machine's IP in CIDR format
```

Then deploy:
```bash
terraform init
terraform plan
terraform apply
```

Save the outputs:
```bash
terraform output
```

## Testing

### Test 1: SSH to Bastion Host

```bash
ssh -i ~/.ssh/sshLinux.pem ec2-user@<BASTION_PUBLIC_IP>
```

**Expected Result**: Successfully connect to bastion host

### Test 2: Copy SSH Key to Bastion

From your local machine (in a new terminal):
```bash
scp -i ~/.ssh/sshLinux.pem ~/.ssh/sshLinux.pem ec2-user@<BASTION_PUBLIC_IP>:~/.ssh/
```

On the bastion, fix permissions:
```bash
chmod 600 ~/.ssh/sshLinux.pem
```

### Test 3: SSH to Private Instance

From the bastion:
```bash
ssh -i ~/.ssh/sshLinux.pem ec2-user@<PRIVATE_INSTANCE_IP>
```

**Expected Result**: Successfully connect to private instance

### Test 4: Verify NAT Gateway and Internet Access

On the private instance:
```bash
yum update -y
```

**Expected Result**: Command succeeds, confirming:
- NAT Gateway routing works
- Private instance can reach internet (outbound only)
- Security groups are correctly configured

## Security Features

1. **Network Isolation**: Private subnet has no direct internet access
2. **Bastion Pattern**: All private instance access tunneled through bastion
3. **Security Groups**: Implement principle of least privilege
   - Bastion accepts SSH from specified IP only
   - Private instance accepts SSH from bastion only
4. **State Locking**: DynamoDB prevents concurrent modifications
5. **Versioned State**: S3 versioning enabled for state recovery

## Outputs

After `terraform apply` in the sandbox environment:

```
bastion_ssh_command = "ssh -i sshLinux.pem ec2-user@<BASTION_IP>"
private_instance_ip = "<PRIVATE_IP>"
public_instance_ip = "<BASTION_IP>"
s3_bucket_name = "x11-assignment-independent-bucket"
vpc_id = "vpc-xxxxxxxxx"
```

## Cleanup

To destroy all resources:

```bash
# Destroy sandbox environment
cd resources/sandbox
terraform destroy

# Destroy bootstrap infrastructure (state backend)
cd resources/bootstrap
terraform destroy
```

**Warning**: Destroying the bootstrap will delete state backend. Only do this when completely done with the project.

## File Excludes

The `.gitignore` file excludes:
- Terraform state files (`*.tfstate`, `*.tfstate.*`)
- `.terraform/` directory
- `.terraform.lock.hcl` (version lock file)
- `terraform.tfvars.local` (local secrets)
- SSH keys (`*.pem`, `*.key`)
- IDE files (`.vscode/`, `.idea/`)
- OS files (`.DS_Store`, `Thumbs.db`)

## Troubleshooting

### Error: Key pair not found
- Ensure the key pair exists in AWS
- Use the key pair name without `.pem` extension in `terraform.tfvars`

### Error: Permission denied (publickey)
- Verify your local IP is correctly set in `terraform.tfvars`
- Check security group rules allow your IP

### Cannot SSH to private instance
- Ensure SSH key is copied to bastion and permissions set to 600
- Verify the private subnet route table points to NAT Gateway

### yum update fails on private instance
- Check NAT Gateway is in a RUNNING state
- Verify private subnet traffic is routed through NAT Gateway
- Confirm security group allows all outbound traffic

## License

This is an educational project for AWS infrastructure learning.

## Author

X11 Terraform Assignment - Infrastructure as Code Practice
