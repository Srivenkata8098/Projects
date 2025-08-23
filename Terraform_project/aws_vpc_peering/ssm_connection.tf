resource "aws_vpc_endpoint" "ssm" {
  vpc_id              = module.vpc1.vpc_id
  service_name        = "com.amazonaws.us-east-1.ssm"
  subnet_ids          = [module.peer_subnet.subnet_id]
  security_group_ids  = [aws_security_group.ec2_endpoints.id]
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
}

resource "aws_vpc_endpoint" "ec2" {
  vpc_id              = module.vpc1.vpc_id
  service_name        = "com.amazonaws.us-east-1.ec2"
  subnet_ids          = [module.peer_subnet.subnet_id]
  security_group_ids  = [aws_security_group.ec2_endpoints.id]
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
}

resource "aws_vpc_endpoint" "ssmmessages" {
  vpc_id              = module.vpc1.vpc_id
  service_name        = "com.amazonaws.us-east-1.ssmmessages"
  subnet_ids          = [module.peer_subnet.subnet_id]
  security_group_ids  = [aws_security_group.ec2_endpoints.id]
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
}

resource "aws_vpc_endpoint" "ec2messages" {
  vpc_id              = module.vpc1.vpc_id
  service_name        = "com.amazonaws.us-east-1.ec2messages"
  subnet_ids          = [module.peer_subnet.subnet_id]
  security_group_ids  = [aws_security_group.ec2_endpoints.id]
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
}



