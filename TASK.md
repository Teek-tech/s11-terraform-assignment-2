X11 Terraform Assignment
Objective
Design and deploy a secure AWS infrastructure using Terraform modules that demonstrates networking, security, and EC2 connectivity best practices.
Requirements
1. Terraform Modules
- Backend module: Configure remote state using S3 and DynamoDB for state locking.
- VPC module: Create a VPC, one public subnet, one private subnet, an Internet Gateway, a NAT Gateway, and appropriate route tables.
- S3 module: Create an independent S3 bucket.
- EC2 module: Create two EC2 instances, one in the public subnet and one in the private subnet.
2. Networking & Connectivity
- The public EC2 instance must have a public IP address and be accessible via SSH from the local machine.
- The public EC2 instance must act as a bastion host.
- The private EC2 instance must not have a public IP.
- The private EC2 instance must access the internet through the NAT Gateway only.
3. Security Groups
- Public EC2 security group: Allow SSH (port 22) from the local machine only.
- Private EC2 security group: Allow SSH (port 22) only from the public EC2 instance. - No direct internet access to the private EC2 instance is allowed.
4. Validation
1. SSH from the local machine into the public EC2 instance.
2. From the public EC2 instance, SSH into the private EC2 instance. 3. On the private EC2 instance, run:
yum update -y
Successful execution confirms that the NAT Gateway, routing, and security group configurations are correct.
5. Deliverables

- Modular Terraform code
- Proper variable usage
- Clear module separation
- Successful end-to-end connectivity test
