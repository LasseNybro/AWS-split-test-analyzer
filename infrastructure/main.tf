terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    encrypt        = true
    dynamodb_table = "terraform-state-lock"
    key            = "${var.service.name}-terraform.tfstate"
    region         = "eu-north-1"
  }
}

provider "aws" {
  region = "eu-north-1"
}

// Split test analyser infrastructure
module "split-test-analyzer" {
    source = "./split-test-analyzer-infrastructure"

    service_name = "split-test-analyser"
}

// Websocket test infrastructure
/* module "websocket-test" {
    source = "./websocket-test-infrastructure"

    service_name = "websocket-test"
} */
