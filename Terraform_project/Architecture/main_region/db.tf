data "aws_secretsmanager_secret" "db_secrets" { //make sure the secret exists
  name = "my-db-credentials"
}
data "aws_secretsmanager_secret_version" "db_secrets_version" {
  secret_id = data.aws_secretsmanager_secret.db_secrets.id
}
locals {
  db_creds = jsondecode(data.aws_secretsmanager_secret_version.db_secrets_version.secret_string)
}
resource "aws_db_subnet_group" "db_group" {
  name       = "aurora-db-subnet-group"
  subnet_ids = [module.private_subnet_db1.subnet_id, module.private_subnet_db2.subnet_id]
  tags = {
    Name = "aurora-db-subnet-group"
  }
}

resource "aws_rds_global_cluster" "aurora" {
  global_cluster_identifier = "aurora-global-cluster"
  engine                    = "aurora-mysql"
}
resource "aws_rds_cluster" "primary" {
  cluster_identifier        = "aurora-main-cluster"
  engine                    = "aurora-mysql"
  engine_mode               = "provisioned"
  master_username           = local.db_creds.username
  master_password           = local.db_creds.password
  database_name             = var.db_name
  vpc_security_group_ids    = [module.security_group_db.security_group_id]
  global_cluster_identifier = aws_rds_global_cluster.aurora.id
  db_subnet_group_name      = aws_db_subnet_group.db_group.name
  availability_zones        = [var.availability_zone_private_db1]
  storage_encrypted         = true
}
resource "aws_rds_cluster_instance" "db_instance" {
  count              = 2
  identifier         = "aurora-db-instance-${count.index}"
  cluster_identifier = aws_rds_cluster.primary.id
  instance_class     = "db.t3.micro"
  engine             = "aurora-mysql"
}
