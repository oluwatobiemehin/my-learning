# This Terraform configuration sets up the following AWS resources:
#
# 1. **VPCs**:
#    - `prd-vpc`: A production VPC with CIDR block `10.0.0.0/16`.
#    - `dev-vpc`: A development VPC with CIDR block `10.10.0.0/16`.
#
# 2. **Subnets**:
#    - Public subnets in `prd-vpc`:
#      - `prd-pub-subnet1`: CIDR block `10.0.0.0/24`, availability zone `us-east-1a`.
#      - `prd-pub-subnet2`: CIDR block `10.0.1.0/24`, availability zone `us-east-1b`.
#      - `prd-pub-subnet3`: CIDR block `10.0.2.0/24`, availability zone `us-east-1c`.
#    - Private subnets in `prd-vpc`:
#      - `prd-priv-subnet1`: CIDR block `10.0.10.0/24`, availability zone `us-east-1a`.
#      - `prd-priv-subnet2`: CIDR block `10.0.11.0/24`, availability zone `us-east-1b`.
#      - `prd-priv-subnet3`: CIDR block `10.0.12.0/24`, availability zone `us-east-1c`.
#
# 3. **Security Groups**:
#    - `dev-sg`: A security group for the development web server in `dev-vpc` allowing inbound HTTP traffic on port 80 from `10.10.0.0/16`.
#
# 4. **Internet Gateway**:
#    - `prd-igw`: An internet gateway attached to `prd-vpc`.
#
# 5. **Route Tables**:
#    - Public route table for `prd-vpc`:
#      - Routes internet traffic (`0.0.0.0/0`) through the internet gateway.
#      - Associated with all public subnets in `prd-vpc`.
#    - Private route table for `prd-vpc`:
#      - Associated with all private subnets in `prd-vpc`.
#
# 6. **Route Table Associations**:
#    - Public subnets are associated with the public route table.
#    - Private subnets are associated with the private route table. 

# ---------------------------------------------------

# Configure Terraform settings and required providers
terraform {

  # Define the providers Terraform needs
  required_providers {

    # AWS provider configuration
    aws = {

      # Official AWS provider source from HashiCorp
      source  = "hashicorp/aws"

      # Use AWS provider version 6.x.x
      version = "~> 6.0.0"
    }
  }
}

# ---------------------------------------------------
# Production VPC
# ---------------------------------------------------

# Create a Production Virtual Private Cloud (VPC)
resource "aws_vpc" "prd-vpc" {

  # CIDR block for the production VPC
  cidr_block = var.prd_vpc_cidr_block

  # Enable DNS hostnames inside the VPC
  enable_dns_hostnames = var.enable_dns_hostnames
}

# ---------------------------------------------------
# Development VPC Module
# ---------------------------------------------------

# Call reusable VPC module for development environment
module "vpc" {

  # Path to local module
  source = "./modules/vpc"

  # CIDR block for development VPC
  vpc_cidr_block = var.dev_cidr_block

  # Name of development VPC
  vpc_name = var.dev_vpc_name
}

# ---------------------------------------------------
# Development Security Group
# ---------------------------------------------------

# Create security group for development web server
resource "aws_security_group" "dev-sg" {

  # Security group name
  name = "dev-sg"

  # Description of security group
  description = "Security group for development web server"

  # Attach security group to VPC created by module
  vpc_id = module.vpc.vpc_id

  # Inbound traffic rules
  ingress {

    # Allow traffic starting from port 80
    from_port = 80

    # Allow traffic ending at port 80
    to_port = 80

    # TCP protocol
    protocol = "tcp"

    # Allow access from this CIDR range only
    cidr_blocks = ["10.10.0.0/16"]
  }
}

# ---------------------------------------------------
# Production Public Subnets
# ---------------------------------------------------

# Public subnet 1 in Availability Zone us-east-1a
resource "aws_subnet" "prd-pub-subnet1" {

  # Attach subnet to production VPC
  vpc_id = aws_vpc.prd-vpc.id

  # CIDR block for subnet
  cidr_block = "10.0.0.0/24"

  # Availability Zone
  availability_zone = "us-east-1a"

  # Resource tags
  tags = {
    Name = "prd-pub-subnet1"
  }
}

# Public subnet 2 in Availability Zone us-east-1b
resource "aws_subnet" "prd-pub-subnet2" {

  vpc_id = aws_vpc.prd-vpc.id

  cidr_block = "10.0.1.0/24"

  availability_zone = "us-east-1b"

  tags = {
    Name = "prd-pub-subnet2"
  }
}

# Public subnet 3 in Availability Zone us-east-1c
resource "aws_subnet" "prd-pub-subnet3" {

  vpc_id = aws_vpc.prd-vpc.id

  cidr_block = "10.0.2.0/24"

  availability_zone = "us-east-1c"

  tags = {
    Name = "prd-pub-subnet3"
  }
}

# ---------------------------------------------------
# Production Private Subnets
# ---------------------------------------------------

# Private subnet 1 in us-east-1a
resource "aws_subnet" "prd-priv-subnet1" {

  vpc_id = aws_vpc.prd-vpc.id

  cidr_block = "10.0.10.0/24"

  availability_zone = "us-east-1a"

  tags = {
    Name = "prd-priv-subnet1"
  }
}

# Private subnet 2 in us-east-1b
resource "aws_subnet" "prd-priv-subnet2" {

  vpc_id = aws_vpc.prd-vpc.id

  cidr_block = "10.0.11.0/24"

  availability_zone = "us-east-1b"

  tags = {
    Name = "prd-priv-subnet2"
  }
}

# Private subnet 3 in us-east-1c
resource "aws_subnet" "prd-priv-subnet3" {

  vpc_id = aws_vpc.prd-vpc.id

  cidr_block = "10.0.12.0/24"

  availability_zone = "us-east-1c"

  tags = {
    Name = "prd-priv-subnet3"
  }
}

# ---------------------------------------------------
# Internet Gateway
# ---------------------------------------------------

# Create Internet Gateway for public internet access
resource "aws_internet_gateway" "prd-igw" {

  # Attach Internet Gateway to production VPC
  vpc_id = aws_vpc.prd-vpc.id
}

# ---------------------------------------------------
# Public Route Table
# ---------------------------------------------------

# Route table for public subnets
resource "aws_route_table" "prd-pub-rt" {

  # Attach route table to VPC
  vpc_id = aws_vpc.prd-vpc.id

  # Define route
  route {

    # Route all internet traffic
    cidr_block = "0.0.0.0/0"

    # Send traffic through Internet Gateway
    gateway_id = aws_internet_gateway.prd-igw.id
  }
}

# Associate public subnet 1 with public route table
resource "aws_route_table_association" "prd-pub-subnet1-assoc" {

  subnet_id = aws_subnet.prd-pub-subnet1.id

  route_table_id = aws_route_table.prd-pub-rt.id
}

# Associate public subnet 2 with public route table
resource "aws_route_table_association" "prd-pub-subnet2-assoc" {

  subnet_id = aws_subnet.prd-pub-subnet2.id

  route_table_id = aws_route_table.prd-pub-rt.id
}

# Associate public subnet 3 with public route table
resource "aws_route_table_association" "prd-pub-subnet3-assoc" {

  subnet_id = aws_subnet.prd-pub-subnet3.id

  route_table_id = aws_route_table.prd-pub-rt.id
}

# ---------------------------------------------------
# Private Route Table
# ---------------------------------------------------

# Route table for private subnets
resource "aws_route_table" "prd-priv-rt" {

  # Attach route table to production VPC
  vpc_id = aws_vpc.prd-vpc.id
}

# Associate private subnet 1 with private route table
resource "aws_route_table_association" "prd-priv-subnet1-assoc" {

  subnet_id = aws_subnet.prd-priv-subnet1.id

  route_table_id = aws_route_table.prd-priv-rt.id
}

# Associate private subnet 2 with private route table
resource "aws_route_table_association" "prd-priv-subnet2-assoc" {

  subnet_id = aws_subnet.prd-priv-subnet2.id

  route_table_id = aws_route_table.prd-priv-rt.id
}

# Associate private subnet 3 with private route table
resource "aws_route_table_association" "prd-priv-subnet3-assoc" {

  subnet_id = aws_subnet.prd-priv-subnet3.id

  route_table_id = aws_route_table.prd-priv-rt.id
}