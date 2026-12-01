variable "porting" {
  type = map(string)

  default = {
    "22"   = "192.168.18.2/32"
    "80"   = "0.0.0.0/0"
    "443"  = "0.0.0.0/0"
    "3306" = "172.31.48.32/32"
  }
}

resource "aws_security_group" "name" {
  name = "securitygroup"

  dynamic "ingress" {
    for_each = var.porting

    content {
      from_port   = tonumber(ingress.key)
      to_port     = tonumber(ingress.key)
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}




resource "aws_instance" "name" {
     ami="ami-000d209a4fc9822c4"
     security_groups = 
    instance_type = "t3.micro"
     tags = {
        Name="myinstance"
    }

  
}