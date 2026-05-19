# Fetch your public IPv4 address specifically
data "http" "my_ip" {
  url = "https://ipv4.icanhazip.com"
}
resource "aws_key_pair" "ec2deployer" {

  key_name   = "terraformkey"
  public_key = file("terraformkey.pub")


}
resource "aws_default_vpc" "default" {

  tags = {

    Name = "Default VPC"


  }


}
resource "aws_security_group" "terraformsec" {

  name        = "terraform security"
  description = "terraform security"
  vpc_id      = aws_default_vpc.default.id

  tags = {


    Name = "terraformsecurity"

  }

}
resource "aws_vpc_security_group_ingress_rule" "allow_ssh" {

  security_group_id = aws_security_group.terraformsec.id
  cidr_ipv4         = "${chomp(data.http.my_ip.response_body)}/32"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22

}
resource "aws_vpc_security_group_ingress_rule" "allow_http" {

  security_group_id = aws_security_group.terraformsec.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80

}
resource "aws_vpc_security_group_ingress_rule" "allow_https" {

  security_group_id = aws_security_group.terraformsec.id
  cidr_ipv6         = "::/0"
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443

}
resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {

  security_group_id = aws_security_group.terraformsec.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 0
  ip_protocol       = "tcp"
  to_port           = 65535

}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv6" {

  security_group_id = aws_security_group.terraformsec.id
  cidr_ipv6         = "::/0"
  from_port         = 0
  ip_protocol       = "tcp"
  to_port           = 65535

}

resource "aws_instance" "web" {

  for_each = tomap(

    {
      Terra1 = "t2.micro",
      Terra2 = "t3.micro",
    }

  )
  depends_on             = [aws_security_group.terraformsec]
  ami                    = var.aws_ami_id
  instance_type          = each.value
  key_name               = aws_key_pair.ec2deployer.key_name
  vpc_security_group_ids = [aws_security_group.terraformsec.id]
  availability_zone      = "us-east-1a"

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
  }

  tags = {

    Name        = each.key
    Project     = "Dove2"
    environment = var.env
  }

  provisioner "file" {

    source      = "web.sh"
    destination = "/tmp/web.sh"

  }

  connection {

    type        = "ssh"
    user        = var.webuser
    private_key = file("terraformkey")
    host        = self.public_ip
  }

  provisioner "remote-exec" {

    inline = [

      "chmod +x /tmp/web.sh",
      "sudo /tmp/web.sh"
    ]

  }



}
output "aws_instance_public_ip" {

  description = "Public IP of the EC2 instance"
  value = {
    for k, v in aws_instance.web : k => v.public_ip

  }
}

