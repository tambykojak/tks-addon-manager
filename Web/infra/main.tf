terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket       = "tk-terraform-state-20261204"
    key          = "tks-addon-manager.tfstate"
    encrypt      = true
    use_lockfile = true
  }
}

# Region comes from AWS_REGION or AWS_DEFAULT_REGION, for both the provider and the S3 backend.
provider "aws" {
  default_tags {
    tags = {
      Project   = "tks-addon-manager"
      ManagedBy = "terraform"
    }
  }
}

data "aws_caller_identity" "current" {}
