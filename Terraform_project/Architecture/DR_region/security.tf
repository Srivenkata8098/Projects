module "dr_ec2_security_group" {
  source              = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/Security?ref=main"
  vpc_id              = module.vpc.vpc_id
  security_group_name = "ec2_security_group"
}
module "ec2_ingress" {
  source            = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/SecurityRule?ref=main"
  type              = "ingress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = module.dr_ec2_security_group.security_group_id
}
module "ec2_to_db_egress" {
  source            = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/SecurityRule?ref=main"
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = module.dr_ec2_security_group.security_group_id
}
module "ec2_to_ssm" {
  source                   = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/SecurityRule?ref=main"
  type                     = "egress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  source_security_group_id = module.security_group_ssm.security_group_id
  security_group_id        = module.dr_ec2_security_group.security_group_id
}
module "dr_ec2_to_db_security_group" {
  source              = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/Security?ref=main"
  vpc_id              = module.vpc.vpc_id
  security_group_name = "db_security_group"
}
module "ec2_to_db_ingress" {
  source            = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/SecurityRule?ref=main"
  type              = "ingress"
  from_port         = 3306
  to_port           = 3306
  protocol          = "tcp"
  cidr_blocks       = ["10.0.1.0/24"]
  security_group_id = module.dr_ec2_to_db_security_group.security_group_id
}
module "ec2_to_db" {
  source            = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/SecurityRule?ref=main"
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = module.dr_ec2_to_db_security_group.security_group_id
}
#Security group for SSM connection
module "security_group_ssm" {
  source              = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/Security?ref=main"
  vpc_id              = module.vpc.vpc_id
  security_group_name = "ssm"
}
module "security_rule_ssm_ingress" {
  source                   = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/SecurityRule?ref=main"
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  source_security_group_id = module.dr_ec2_security_group.security_group_id
  security_group_id        = module.security_group_ssm.security_group_id
}
module "security_rule_ssm_egress" {
  source            = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/SecurityRule?ref=main"
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = module.security_group_ssm.security_group_id
}