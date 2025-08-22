#Security group and rules for the web server
module "security_group_web" {
  source              = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/Security?ref=main"
  vpc_id              = module.vpc.vpc_id
  security_group_name = "web"
}

module "security_rule_web_ingress" {
  source            = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/SecurityRule?ref=main"
  type              = "ingress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = module.security_group_web.security_group_id
}
module "security_rule_web_egress" {
  source            = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/SecurityRule?ref=main"
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = module.security_group_web.security_group_id
}
# Security group and rules for the application server
module "security_group_app" {
  source              = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/Security?ref=main"
  vpc_id              = module.vpc.vpc_id
  security_group_name = "app"
}
module "security_rule_app_ingress" {
  source            = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/SecurityRule?ref=main"
  type              = "ingress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  cidr_blocks       = ["10.0.1.0/24"]
  security_group_id = module.security_group_app.security_group_id
}
module "security_rule_app_egress" {
  source            = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/SecurityRule?ref=main"
  type              = "egress"
  from_port         = 3306
  to_port           = 3306
  protocol          = "tcp"
  cidr_blocks       = ["10.0.4.0/24"]
  security_group_id = module.security_group_app.security_group_id
}
module "security_rule_app_egress_1" {
  source                   = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/SecurityRule?ref=main"
  type                     = "egress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  source_security_group_id = module.security_group_ssm.security_group_id
  security_group_id        = module.security_group_app.security_group_id
}
# Security group and rules for the database server
module "security_group_db" {
  source              = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/Security?ref=main"
  vpc_id              = module.vpc.vpc_id
  security_group_name = "db"
}
module "security_rule_db_ingress" {
  source            = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/SecurityRule?ref=main"
  type              = "ingress"
  from_port         = 3306
  to_port           = 3306
  protocol          = "tcp"
  cidr_blocks       = ["10.0.2.0/24"]
  security_group_id = module.security_group_db.security_group_id
}
module "security_rule_db_ingress_app2" {
  source            = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/SecurityRule?ref=main"
  type              = "ingress"
  from_port         = 3306
  to_port           = 3306
  protocol          = "tcp"
  cidr_blocks       = ["10.0.3.0/24"]
  security_group_id = module.security_group_db.security_group_id
}
module "security_rule_db_egress" {
  source            = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/SecurityRule?ref=main"
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = module.security_group_db.security_group_id
}

#Security group and rules for Load Balancer
module "security_group_lb" {
  source              = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/Security?ref=main"
  vpc_id              = module.vpc.vpc_id
  security_group_name = "lb"
}
module "security_rule_lb_ingress" {
  source            = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/SecurityRule?ref=main"
  type              = "ingress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = module.security_group_lb.security_group_id
}
module "security_rule_lb_egress_app1" {
  source            = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/SecurityRule?ref=main"
  type              = "egress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  cidr_blocks       = ["10.0.2.0/24"]
  security_group_id = module.security_group_lb.security_group_id
}
module "security_rule_lb_egress_app2" {
  source            = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/SecurityRule?ref=main"
  type              = "egress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  cidr_blocks       = ["10.0.3.0/24"]
  security_group_id = module.security_group_lb.security_group_id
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
  source_security_group_id = module.security_group_app.security_group_id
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