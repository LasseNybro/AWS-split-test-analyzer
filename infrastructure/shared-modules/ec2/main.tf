data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"]
}

resource "aws_security_group" "security_group" {
  name        = "${var.service_name}-security-group"
  description = "Allow inbound traffic from my ip"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.service_name}-security-group"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_tls_ipv4" {
  security_group_id = aws_security_group.security_group.id
  cidr_ipv4         = var.my_ip
  from_port         = 443
  ip_protocol       = "tcp"
}

resource "aws_internet_gateway" "igw" {
  vpc_id = var.vpc_id

  tags = {
    Name = "${var.service_name}-igw"
  }
}

resource "aws_route_table" "public_rt" {
  vpc_id = var.vpc_id

  tags = {
    Name = "${var.service_name}-public-rt"
  }
}

resource "aws_route" "default_route" {
  route_table_id         = aws_route_table.public_rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.my_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_subnet" "my_subnet" {
  vpc_id            = var.vpc_id
  cidr_block        = var.subnet_range
  availability_zone = "eu-north-1a"

  map_public_ip_on_launch = true

  tags = {
    Name = "${var.service_name}-subnet"
  }
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.security_group.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

resource "aws_instance" "websocket_instance" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.micro"
  subnet_id     = aws_subnet.my_subnet.id

  vpc_security_group_ids = [aws_security_group.security_group.id]

  tags = {
    Name = "${var.service_name}-instance"
  }

  user_data = <<-EOF
              #!/bin/bash
              apt-get update -y
              apt-get install -y docker.io git

              # Allow ubuntu user to run docker
              usermod -aG docker ubuntu

              # Clone your repo (replace with your GitHub repo URL)
              cd /home/ubuntu
              git clone https://github.com/LasseNybro/AWS-websocket-test.git websocket-app
              cd websocket-app

              # Build and run the container
              docker build -t websocket-server .
              docker run -d -p 8080:8080 \
                -e AWS_REGION=eu-north-1 \
                -e DYNAMODB_TABLE=${var.dynamodb_name} \
                websocket-server
              EOF
}
