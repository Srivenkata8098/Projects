data "terraform_remote_state" "main_region" {
  backend = "s3"
  config = {
    bucket = "my-terraform-state-bucket-nv-region" //make sure S3 and DynamoDB tables exist
    key    = "main-region/terraform.tfstate"
    region = "us-east-1"
  }
}


resource "aws_db_subnet_group" "dr_subnet_group" {
  name       = "aurora-dr-subnet-group"
  subnet_ids = [module.dr_subnet.subnet_id, module.dr_subnet_2.subnet_id]
  tags = {
    Name = "aurora-dr-subnet-group"
  }
}

resource "aws_rds_cluster" "dr" {
  cluster_identifier        = "aurora-dr-cluster"
  engine                    = "aurora-mysql"
  global_cluster_identifier = data.terraform_remote_state.main_region.outputs.global_cluster_identifier
  db_subnet_group_name      = aws_db_subnet_group.dr_subnet_group.name
  source_region             = "us-west-1"
  storage_encrypted         = true
  vpc_security_group_ids    = [module.dr_ec2_to_db_security_group.security_group_id]
}

resource "aws_rds_cluster_instance" "dr_instance" {
  count              = 1
  identifier         = "aurora-dr-instance-${count.index}"
  cluster_identifier = aws_rds_cluster.dr.id
  instance_class     = "db.t3.micro"
  engine             = "aurora-mysql"
}