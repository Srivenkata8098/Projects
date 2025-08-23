terraform {
  backend "s3" {
    bucket  = "my-terraform-state-bucket-nc-region" //make sure S3 and DynamoDB tables exist
    key     = "dr-region/terraform.tfstate"
    region  = "us-west-1"
    encrypt = true
  }
}