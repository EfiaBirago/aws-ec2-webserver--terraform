provider "aws" {
  region = "us-east-1"
}

resource "aws_security_group" "my_sg" {
    name = "my_sg"
    description = "SSH and HTTP"

    ingress {
        description = "SSH"
        from_port = 22
        to_port = 22
        protocol = "tcp"
        cidr_blocks = [ "0.0.0.0/0" ]
    
    }

    ingress {
        description = "HTTP"
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"] 
    }
  
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "webserver" {
    ami = "ami-08a6efd148b1f7504"
    instance_type = "t2.micro"
    key_name = "NewKeypair"
    vpc_security_group_ids = [ aws_security_group.my_sg.id ]

    user_data = <<-EOF
                #!/bin/bash
                sudo yum update -y
                sudo yum install -y httpd
                sudo systemctl start httpd
                sudo systemctl enable httpd
                echo "<h1>Hello this is my very first terraform project to deploy a website on an EC2 instance!!!!</h1>" > /var/www/html/index.html
                EOF
    tags = {
        Name = "SimpleWebserver"
    }
}

output "public_ip" {
  value = aws_instance.webserver.public_ip
}