terraform {
  backend "s3" {
    bucket = "amzn-s3-terraform-backend-891377298098-us-east-1-an"
    key    = "tfconfig-eks/terraform.tfstate"
    region = "us-east-1"
  }
}
