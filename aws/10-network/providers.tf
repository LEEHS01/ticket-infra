terraform {
  required_version = ">= 1.14.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0" # Regional NAT(availability_mode)는 최신 6.x에서 지원. init 후 lock 버전 확인
    }
  }

  backend "s3" {
    bucket       = "overtheuniverse-ticketservice-tfstate" # 버킷 이름
    key          = "aws/10-network/terraform.tfstate"
    region       = "ap-northeast-2"
    encrypt      = true
    use_lockfile = true
  }
}

# 자격 증명은 코드에 넣지 않는다. 실행 전에 $env:AWS_PROFILE = "terraform-apply"
provider "aws" {
  region = local.region

  default_tags {
    tags = {
      Organization = local.org
      Project      = local.project
      Owner        = local.owner
      ManagedBy    = "Terraform"
    }
  }
}
