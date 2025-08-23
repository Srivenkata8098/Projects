provider "aws" {
  region = "us-west-1"
}
module "vpc" {
  source   = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/VPC?ref=main"
  vpc_cidr = var.vpc_cidr
  vpc_name = var.vpc_name
}
module "dr_subnet" {
  source                  = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/Subnet?ref=main"
  vpc_id                  = module.vpc.vpc_id
  subnet_cidr             = var.subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = var.map_public_ip_on_launch
  subnet_name             = var.subnet_name
}
module "dr_subnet_2" {
  source                  = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/Subnet?ref=main"
  vpc_id                  = module.vpc.vpc_id
  subnet_cidr             = var.subnet_cidr_2
  availability_zone       = var.availability_zone_2
  map_public_ip_on_launch = var.map_public_ip_on_launch_2
  subnet_name             = var.subnet_name_2
}
resource "aws_route_table" "route" {
  vpc_id = module.vpc.vpc_id
  tags = {
    Name = "my-route-table"
  }
}

resource "aws_route_table_association" "route_association" {
  subnet_id      = module.dr_subnet.subnet_id
  route_table_id = aws_route_table.route.id
}