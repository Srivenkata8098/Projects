data "aws_iam_role" "ssm_role" {
  name = "role_ssm"
}
resource "aws_vpc_endpoint" "ssm" {
  vpc_id              = module.vpc.vpc_id
  service_name        = "com.amazonaws.us-east-1.ssm"
  subnet_ids          = [module.private_subnet_app1.subnet_id, module.private_subnet_app2.subnet_id]
  security_group_ids  = [module.security_group_ssm.security_group_id]
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
}
resource "aws_vpc_endpoint" "ec2" {
  vpc_id              = module.vpc.vpc_id
  service_name        = "com.amazonaws.us-east-1.ec2"
  subnet_ids          = [module.private_subnet_app1.subnet_id, module.private_subnet_app2.subnet_id]
  security_group_ids  = [module.security_group_ssm.security_group_id]
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
}
resource "aws_vpc_endpoint" "ssm_message" {
  vpc_id              = module.vpc.vpc_id
  service_name        = "com.amazonaws.us-east-1.ssm-messages"
  subnet_ids          = [module.private_subnet_app1.subnet_id, module.private_subnet_app2.subnet_id]
  security_group_ids  = [module.security_group_ssm.security_group_id]
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
}
resource "aws_vpc_endpoint" "ec2_message" {
  vpc_id              = module.vpc.vpc_id
  service_name        = "com.amazonaws.us-east-1.ec2messages"
  subnet_ids          = [module.private_subnet_app1.subnet_id, module.private_subnet_app2.subnet_id]
  security_group_ids  = [module.security_group_ssm.security_group_id]
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
}