resource "aws_key_pair" "name" {
    key_name = "task"
    public_key = file("/Users/ajaypandey/.ssh/id_ed25519.pub")

  
}
resource "aws_instance" "name" {
    ami="ami-000d209a4fc9822c4"
    instance_type = "t3.micro"
     tags = {
        Name="myinstance"
    }
    key_name = aws_key_pair.name.key_name
#     connection {
#       type = "ssh"
#       user = "ec2-user"
#       private_key = file("/Users/ajaypandey/.ssh/id_ed25519")
#       host = self.public_ip
#       timeout = "2m"
#     }

#     provisioner "file" {
#     source      = "demo"
#     destination = "/home/ec2-user/demo"
# }
      
#     provisioner "remote-exec" {
#     inline = [
#         "touch /home/ec2-user/file200",
#         "echo 'hello from veera' >> /home/ec2-user/file200"
#     ]
  
# }

}


resource "null_resource" "name" {
    provisioner "remote-exec" {
        connection {
       type = "ssh"
      user = "ec2-user"
       private_key = file("/Users/ajaypandey/.ssh/id_ed25519")
       host = aws_instance.name.public_ip
       timeout = "2m"
     }
    inline = [
        "touch /home/ec2-user/file200",
         "echo 'hello from veera' >> /home/ec2-user/file200"
     ]
  
}
triggers = {always_run="${timestamp()}"
}
    } 

  

