resource "aws_instance" "name" {
    ami=var.ami-id
    instance_type = var.instance_type
     tags = {
        Name="my_vpc"
    }
  
  
}