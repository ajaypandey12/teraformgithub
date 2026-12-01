module "test" {
    source = "../demoday6"
  instance_type = "t3.micro"
  instance_name="myinstance"
  ami_id = "ami-000d209a4fc9822c4"

  
}