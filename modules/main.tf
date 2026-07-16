#VPC

resource "aws_vpc" "this" {
    cidr_block = var.vpc_cidr

    tags = {
      name = var.vpc_name
    }
}

#Internet Gateway
resource "aws_internet_gateway" "igw" {
    vpc_id = aws_vpc.this.id

    tags = {
      name = "${var.vpc_name}-igw"
    }
}

#public Subnet
resource "aws_subnet" "public" {
    vpc_id                   = aws_vpc.this.id
    cidr_block               = var.subnet_cidr
    map_public_ip_on_launch  = true
    availability_zone        = var.az
}

#route table
resource "aws_route_table" "Public_rt" {
    vpc_id = aws_vpc.this.id

    route {
        cidr_block ="0.0.0.0/0"
        gateway_id = aws_internet_gateway.igw.id
    }
    tags = {
        name = "${var.vpc_name}-public-rt"
    }
}

#route Table association
resource "aws_security_group" "ssh_sg" {
  name        = "${var.vpc_name}-ssh_sg"
  description = "Allow SSH"
  vpc_id      = aws_vpc.this.id

  ingress {
    description = "ssh"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks  = ["0.0.0.0/0"]
  }

  tags = {
    name = "${var.vpc_name}-ssh-sg"
  }
}


# ubuntu AMI 

data "aws_ami" "ubuntu" {
    most_recent = true
    owners = ["099720109477"]

    filter {
        name = "name"
        values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
    }
}

#EC2 instance
resource "aws_instance" "ec2" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.ssh_sg.id]
  key_name               = var.key_name
  
  tags = {
    name = var.instance_name
  }
}

