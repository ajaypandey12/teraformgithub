
variable "coun" {
    default = ["dev","trst","prod"]
  
}
resource "aws_instance" "name" {
    ami="ami-000d209a4fc9822c4"
    instance_type = "t3.micro"
     tags = {
        Name=each.key
    }
    for_each = toset(var.coun)
}