provider "aws" {
  region = "us-east-1"
}
module "vpc1" {
  source   = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//mod/module/VPC?ref=main"
  vpc_cidr = var.vpc_cidr
  vpc_name = var.vpc_name
}

module "vpc2" {
  source   = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//mod/module/VPC?ref=main"
  vpc_cidr = var.vpc_cidr2
  vpc_name = var.vpc_name2
}

module "peer_subnet" {
  source                  = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//mod/module/subnet?ref=main"
  vpc_id                  = module.vpc1.vpc_id
  subnet_cidr             = var.subnet_cidr_peer
  availability_zone       = var.availability_zone_peer
  map_public_ip_on_launch = var.map_public_ip_on_launch_peer
  subnet_name             = "peer-subnet"
}

module "aws_subnet" {
  source                  = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//mod/module/subnet?ref=main"
  vpc_id                  = module.vpc2.vpc_id
  subnet_cidr             = var.subnet_cidr_peer_dest
  availability_zone       = var.availability_zone_peer_dest
  map_public_ip_on_launch = var.map_public_ip_on_launch_peer_dest
  subnet_name             = "peer-dest-subnet"
}

data "aws_iam_role" "ssm_role" {
  name = "role_ssm"
}


module "ec2_peer" {
  source         = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//mod/module/ec2?ref=main"
  ami_id         = var.ami
  instance_type  = var.instance_type
  subnet_id      = module.peer_subnet.subnet_id
  key_name       = var.key_name
  security_group = [aws_security_group.vpc_peering_sg.id, aws_security_group.instance_sg.id]
  instance_name  = "peer-instance"
  iam_role       = data.aws_iam_role.ssm_role.name
  associate_public_ip_address = false
}

module "ec2_peer_dst" {
  source         = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//mod/module/ec2?ref=main"
  ami_id         = var.ami
  instance_type  = var.instance_type
  subnet_id      = module.aws_subnet.subnet_id
  key_name       = var.key_name
  security_group = [aws_security_group.vpc_peering_sg_dst.id]
  instance_name  = "peer-instance-dst"
  iam_role       = data.aws_iam_role.ssm_role.name
  associate_public_ip_address = false
}

resource "aws_route_table" "peer_rt" {
  vpc_id = module.vpc1.vpc_id
  tags = {
    Name = "peer-route-table"
  }
}

resource "aws_route_table" "peer_rt_dst" {
  vpc_id = module.vpc2.vpc_id
  tags = {
    Name = "peer-route-table-dest"
  }

}

resource "aws_route_table_association" "peer_rt_ass" {
  route_table_id = aws_route_table.peer_rt.id
  subnet_id      = module.peer_subnet.subnet_id
}

resource "aws_route_table_association" "peer_rt_ass_dst" {
  route_table_id = aws_route_table.peer_rt_dst.id
  subnet_id      = module.aws_subnet.subnet_id
}

resource "aws_vpc_peering_connection" "my_peer" {
  vpc_id      = module.vpc1.vpc_id
  peer_vpc_id = module.vpc2.vpc_id
  auto_accept = true
  tags = {
    Name = "my-peering1"
  }
}

resource "aws_route" "vpc1_to_vpc2" {
  depends_on                = [aws_vpc_peering_connection.my_peer]
  route_table_id            = aws_route_table.peer_rt.id
  destination_cidr_block    = module.vpc2.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.my_peer.id
}

resource "aws_route" "vpc2_to_vpc1" {
  depends_on                = [aws_vpc_peering_connection.my_peer]
  route_table_id            = aws_route_table.peer_rt_dst.id
  destination_cidr_block    = module.vpc1.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.my_peer.id
}