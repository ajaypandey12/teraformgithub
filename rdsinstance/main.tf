
provider "aws" {
  region = "ap-southeast-2"
}

# 1. VPC
resource "aws_vpc" "name" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "project-vpc"
  }
}

# 2. Internet Gateway
resource "aws_internet_gateway" "name" {
  vpc_id = aws_vpc.name.id
}

# 3. Public subnet
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.name.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-southeast-2a"
  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet"
  }
}
resource "aws_subnet" "public2" {
  vpc_id                  = aws_vpc.name.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-southeast-2b"
  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet2"
  }
}

# 4. Private subnet 1
resource "aws_subnet" "private1" {
  vpc_id            = aws_vpc.name.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "ap-southeast-2a"

  tags = {
    Name = "private-subnet-1"
  }
}

# 5. Private subnet 2
resource "aws_subnet" "private2" {
  vpc_id            = aws_vpc.name.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = "ap-southeast-2b"

  tags = {
    Name = "private-subnet-2"
  }
}

# 6. Public route table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.name.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.name.id
  }
}

# 7. Public route association
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# 8. EC2 Security Group
resource "aws_security_group" "ec2_sg" {
  name   = "ec2-security"
  vpc_id = aws_vpc.name.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 9. RDS Security Group
resource "aws_security_group" "rds_sg" {
  name   = "rds-security"
  vpc_id = aws_vpc.name.id

  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2_sg.id]
  }
}

# 10. DB Subnet Group
resource "aws_db_subnet_group" "name" {
  name = "my-db-subnet-group"

  subnet_ids = [
    aws_subnet.private1.id,
    aws_subnet.private2.id
  ]
}

# 11. RDS MySQL Instance
resource "aws_db_instance" "name" {
    
  identifier = "my-mysql-db"

  engine         = "mysql"
  engine_version = "8.0"
  instance_class = "db.t3.micro"

  allocated_storage = 20
  storage_type      = "gp3"
  

  db_name  = "projectdb"
  username = "admin"

  # Set password through TF_VAR_db_password
  password = var.db_password
  
  db_subnet_group_name   = aws_db_subnet_group.name.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]

  publicly_accessible = false
  skip_final_snapshot = true
}






resource "aws_instance" "bastion" {
    depends_on = [ aws_db_instance.name ]
  ami                         = "ami-000d209a4fc9822c4b"
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.ec2_sg.id]
  associate_public_ip_address = true


  tags = {
    Name = "bastion-ec2"
  }
}
