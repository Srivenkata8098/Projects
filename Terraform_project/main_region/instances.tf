module "web" {
  source                      = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/ec2?ref=main"
  ami_id                      = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = module.public_subnet.subnet_id
  key_name                    = var.key_name
  security_group              = [module.security_group_web.security_group_id]
  iam_role                    = var.iam_role
  associate_public_ip_address = var.associate_public_ip_address_web
  instance_name               = var.instance_name_web
}
module "private_1" {
  source                      = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/ec2?ref=main"
  ami_id                      = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = module.private_subnet_app1.subnet_id
  key_name                    = var.key_name
  security_group              = [module.security_group_app.security_group_id]
  iam_role                    = var.iam_role
  associate_public_ip_address = var.associate_public_ip_address
  instance_name               = var.instance_name_prv_1
}
module "private_2" {
  source                      = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/ec2?ref=main"
  ami_id                      = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = module.private_subnet_app2.subnet_id
  key_name                    = var.key_name
  security_group              = [module.security_group_app.security_group_id]
  iam_role                    = var.iam_role
  associate_public_ip_address = var.associate_public_ip_address
  instance_name               = var.instance_name_prv_2
}