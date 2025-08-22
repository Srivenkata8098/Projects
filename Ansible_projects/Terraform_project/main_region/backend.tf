terraform {
  backend "s3" {
    bucket  = "my-terraform-state-bucket-nv-region" //make sure S3 and DynamoDB tables exist
    key     = "main-region/terraform.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}