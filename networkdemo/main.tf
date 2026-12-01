
resource "aws_vpc" "name" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "myvpc"
  }
}

# Public subnet
resource "aws_subnet" "name" {
  vpc_id            = aws_vpc.name.id
  cidr_block        = "10.0.0.0/24"
  availability_zone = "us-east-1a"

  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet"
  }
}

# Private subnet
resource "aws_subnet" "name2" {
  vpc_id            = aws_vpc.name.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1b"

  tags = {
    Name = "private-subnet"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "name" {
  vpc_id = aws_vpc.name.id

  tags = {
    Name = "myinternetgateway"
  }
}

# Public route table
resource "aws_route_table" "name" {
  vpc_id = aws_vpc.name.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.name.id
  }

  tags = {
    Name = "myroutetable"
  }
}

# Public route table association
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.name.id
  route_table_id = aws_route_table.name.id
}

# Elastic IP for NAT Gateway
resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Name = "nat-eip"
  }
}

# NAT Gateway (in public subnet)
resource "aws_nat_gateway" "name" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.name.id

  tags = {
    Name = "mynatgateway"
  }

  depends_on = [aws_internet_gateway.name]
}

# Private route table
resource "aws_route_table" "name2" {
  vpc_id = aws_vpc.name.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.name.id
  }

  tags = {
    Name = "myroutetable2"
  }
}

# Private route table association
resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.name2.id
  route_table_id = aws_route_table.name2.id
}


resource "aws_security_group" "public_sg" {
  name        = "public-sg"
  description = "Security group for public EC2"
  vpc_id      = aws_vpc.name.id

  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["YOUR_PUBLIC_IP/32"]
  }

  ingress {
    description = "HTTP access"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "public-sg"
  }
}



resource "aws_security_group" "private_sg" {
  name        = "private-sg"
  description = "Security group for private EC2"
  vpc_id      = aws_vpc.name.id

  ingress {
    description     = "SSH from public EC2"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.public_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "private-sg"
  }
}




#creation of insance in plbic subnnet
resource "aws_instance" "name" {
    ami="ami-000d209a4fc9822c4"
    instance_type = "t3.micro"
     tags = {
        Name="myinstance"
    }
    subnet_id = aws_subnet.name.id
    security_groups = [aws_security_group.public_sg]
  
}