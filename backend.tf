terraform {
  required_version = ">= 1.3.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }

  # Optional: Remote state per workspace (recommended for teams)
  backend "s3" {
    bucket         = "mg-terraform-s3-bucket-new"
    key            = "infra/terraform.tfstate"
    region         = "us-east-1"
    #dynamodb_table = "terraform-lock"
    #encrypt        = true
   }
}