# Security Groups
resource "aws_security_group" "bastion_sg" {
  name        = "${var.app_name}-bastion-sg"
  description = "Security group for bastion host"
  vpc_id      = var.vpc_id
  
  ingress {
    description = "SSH from local machine"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.local_ip]
  }
  
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  tags = {
    Name    = "${var.app_name}-bastion-sg"
    Project = var.app_name
  }
}

resource "aws_security_group" "private_sg" {
  name        = "${var.app_name}-private-sg"
  description = "Security group for private instance"
  vpc_id      = var.vpc_id
  
  ingress {
    description     = "SSH from bastion host"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion_sg.id]
  }
  
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  tags = {
    Name    = "${var.app_name}-private-sg"
    Project = var.app_name
  }
}

# EC2 Instances
resource "aws_instance" "bastion" {
  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = "t3.micro"
  subnet_id              = var.public_subnet_id
  vpc_security_group_ids = [aws_security_group.bastion_sg.id]
  key_name               = var.key_name
  associate_public_ip_address = true
  
  tags = {
    Name    = "${var.app_name}-bastion-host"
    Project = var.app_name
  }
}

resource "aws_instance" "private" {
  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = "t3.micro"
  subnet_id              = var.private_subnet_id
  vpc_security_group_ids = [aws_security_group.private_sg.id]
  key_name               = var.key_name
  
  tags = {
    Name    = "${var.app_name}-private-instance"
    Project = var.app_name
  }
}

# Data source for specific Amazon Linux 2 AMI
data "aws_ami" "amazon_linux_2" {
  most_recent = false

  filter {
    name   = "image-id"
    values = ["ami-0532be01f26a3de55"]
  }
}


# Data source for latest Amazon Linux 2 AMI

# data "aws_ami" "amazon_linux_2" {
#   most_recent = true
#   owners      = ["amazon"]
  
#   filter {
#     name   = "name"
#     values = ["amzn2-ami-hvm-*-x86_64-gp2"] // 
#   }
  
#   filter {
#     name   = "virtualization-type"
#     values = ["hvm"]
#   }
# }

# amzn2-ami-hvm-*-x86_64-gp2
# │     │    │   │         │
# │     │    │   │         └─ Storage type (gp2 EBS)
# │     │    │   └────────── CPU architecture (64-bit Intel/AMD)
# │     │    └────────────── Version wildcard (* = any version)
# │     └────────────────── Virtualization type (HVM)
# └──────────────────────── Amazon Linux 2
