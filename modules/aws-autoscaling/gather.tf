data "aws_ami" "ami" {
  most_recent = true

  filter {
    name   = "name"
    values = [var.ami_name]
  }

  owners = ["099720109477"] 
}

data "aws_security_group" "web-sg" {
  filter {
    name   = "tag:Name"
    values = [var.web_sg_name]
  }
}

data "aws_subnet" "public_subnet1" {
  filter {
    name   = "tag:Name"
    values = [var.public_subnet_name1]
  }
}

data "aws_subnet" "public_subnet2" {
  filter {
    name   = "tag:Name"
    values = [var.public_subnet_name2]
  }
}

data "aws_lb_target_group" "tg" {
  tags = {
    Name = var.tg_name
  }
}

data "aws_iam_instance_profile" "instance-profile" {
  name = var.instance_profile_name
}