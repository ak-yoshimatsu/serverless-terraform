# -----------------------------------------------------------------------------
# environments/dev/providers.tf
# -----------------------------------------------------------------------------

terraform {
  required_version = ">= 1.7.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.0"
    }
  }

  # リモートステート（本番運用時はコメントアウトを外して使用）
  # backend "s3" {
  #   bucket         = "your-tfstate-bucket"
  #   key            = "serverless-app/dev/terraform.tfstate"
  #   region         = "ap-northeast-1"
  #   dynamodb_table = "terraform-state-lock"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = "ap-northeast-1"

  default_tags {
    tags = {
      ManagedBy = "terraform"
      Service   = "serverless-app"
      Env       = "dev"
    }
  }
}
