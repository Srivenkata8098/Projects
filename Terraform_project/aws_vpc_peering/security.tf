# Security Group for VPC Peering vpc1
resource "aws_security_group" "vpc_peering_sg" {
  vpc_id = module.vpc1.vpc_id
  name   = "vpc_peering_sg"
}

resource "aws_security_group_rule" "ingress_vpc_peering" {
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  source_security_group_id = aws_security_group.vpc_peering_sg_dst.id
  security_group_id        = aws_security_group.vpc_peering_sg.id
}
resource "aws_security_group_rule" "egress_vpc_peering_source" {
  type                     = "egress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  source_security_group_id = aws_security_group.vpc_peering_sg.id
  security_group_id        = aws_security_group.vpc_peering_sg_dst.id
}

resource "aws_security_group_rule" "egress_vpc_peering" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.vpc_peering_sg.id
}

# Security Group for VPC Peering vpc2
resource "aws_security_group" "vpc_peering_sg_dst" {
  vpc_id = module.vpc2.vpc_id
  name   = "vpc_peering_sg"
}

resource "aws_security_group_rule" "ingress_vpc_peering_dst" {
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  source_security_group_id = aws_security_group.vpc_peering_sg.id
  security_group_id        = aws_security_group.vpc_peering_sg_dst.id
}
resource "aws_security_group_rule" "egress_vpc_peering_dst" {
  type                     = "egress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  source_security_group_id = aws_security_group.vpc_peering_sg_dst.id
  security_group_id        = aws_security_group.vpc_peering_sg.id
}

resource "aws_security_group_rule" "egress_vpc_peering_dst_all" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.vpc_peering_sg_dst.id
}
#security groups for endpoints and instances
resource "aws_security_group" "ec2_endpoints" {
  vpc_id = module.vpc1.vpc_id
  name   = "ec2_endpoints"
}

resource "aws_security_group_rule" "ingress_ec2_endpoints" {
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.instance_sg.id
  security_group_id        = aws_security_group.ec2_endpoints.id
}
resource "aws_security_group_rule" "egress_ec2_endpoints" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.ec2_endpoints.id
}

resource "aws_security_group" "instance_sg" {
  vpc_id = module.vpc1.vpc_id
  name   = "instance_sg"
}

resource "aws_security_group_rule" "ingress_ec2_instance" {
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.ec2_endpoints.id
  security_group_id        = aws_security_group.instance_sg.id
}
resource "aws_security_group_rule" "egress_ec2_instance" {
  type                     = "egress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.ec2_endpoints.id
  security_group_id        = aws_security_group.instance_sg.id
}
resource "aws_security_group_rule" "egress_ec2_instance_all" {
  type                     = "egress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  cidr_blocks = ["0.0.0.0/0"]
  security_group_id        = aws_security_group.instance_sg.id
}
