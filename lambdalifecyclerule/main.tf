resource "aws_instance" "name" {
    ami="ami-000d209a4fc9822c4b"
    instance_type = "t3.micro"
     tags = {
        Name="my_vpc"
    }
  
  lifecycle {
    create_before_destroy = true
  }
#   lifecycle {
#     ignore_changes = [ tags ]
#   }
#   lifecycle {
#     prevent_destroy = true
#   }
}