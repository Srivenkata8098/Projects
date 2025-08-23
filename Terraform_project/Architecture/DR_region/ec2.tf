module "dr_ec2" {
  source                      = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/ec2?ref=main"
  ami_id                      = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = module.dr_subnet.subnet_id
  key_name                    = var.key_name
  security_group              = [module.dr_ec2_security_group.security_group_id]
  iam_role                    = var.iam_role
  associate_public_ip_address = var.associate_public_ip_address
  instance_name               = var.instance_name
}