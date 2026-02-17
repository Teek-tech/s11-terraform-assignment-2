# Standardized AWS Infrastructure Modules

This directory contains a suite of standardized, production-ready Terraform modules for deploying AWS infrastructure. These modules are designed to be reusable, secure by default, and easy to integrate into your Terraform projects.

## Directory Structure

```plaintext
standardized/
├── modules/
│   ├── vpc/          # Virtual Private Cloud module
│   ├── ec2/          # EC2 Instance module
│   └── s3/           # S3 Bucket module
├── resources/        # Example implementations and resources
└── README.md         # This file
```

## Modules Overview

### 1. VPC Module (`modules/vpc`)
Creates a fully configured Virtual Private Cloud (VPC) with:
*   Public and Private subnets across multiple Availability Zones.
*   Internet Gateway for public access.
*   NAT Gateways for secure private outbound access.
*   Route tables and associations.
*   VPC Flow Logs integration.

### 2. EC2 Module (`modules/ec2`)
Provisions EC2 instances with:
*   Support for standalone instances (bastion hosts, app servers).
*   Dynamic Security Group creation.
*   EBS volume management (Root + Additional).
*   Elastic IP (EIP) support.
*   CloudWatch monitoring and alarms.
*   Instance scheduling and hibernation support.

### 3. S3 Module (`modules/s3`)
Manages S3 buckets with comprehensive features:
*   Enforced Server-Side Encryption (AES256/KMS).
*   Public Access Blocking.
*   Versioning and Lifecycle rules.
*   Cross-Origin Resource Sharing (CORS).
*   Access Logging and Inventory.
*   Replication and Intelligent-Tiering.

## Prerequisites

To use these modules, ensure you have the following installed:
*   **Terraform**: Version `1.0` or later.
*   **AWS CLI**: Configured with appropriate credentials.

## Usage Guide

1.  **Navigate to your project directory.**
2.  **Create a `main.tf` file.**
3.  **Instantiate the methods** by referencing the local paths.

```hcl
module "my_vpc" {
  source = "./standardized/modules/vpc"
  name   = "production-vpc"
  # ... options
}
```

4.  **Run Terraform:**
    ```bash
    terraform init
    terraform plan
    terraform apply
    ```

## Best Practices

*   **State Management**: Always use a remote backend (like S3 + DynamoDB) for state storage in production.
*   **Variable Files**: Use `terraform.tfvars` to manage environment-specific variables.
*   **Versioning**: Pin module versions if you move these to a registry.

## License

This project is licensed under the MIT License - see the LICENSE file for details.
