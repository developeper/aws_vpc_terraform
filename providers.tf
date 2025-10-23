terraform {
  required_version = "~> 1.13"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
  backend "s3" {
    bucket         = "pepelopez-artefactos-tf"
    key            = "eu-south-2/test/terraform.tfstate"
    region         = local.region
    dynamodb_table = "estados_tf_lockid"
  }
}

provider "aws" {
  region = local.region
}