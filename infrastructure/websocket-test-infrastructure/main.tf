locals {
  my_ip = "85.191.38.246/32"
}

module "dynamodb" {
    source = "../shared-modules/dynamodb"

    service_name = var.service_name
}

module "vpc" {
    source = "../shared-modules/vpc"

    service_name = var.service_name
}

module "ec2" {
    source = "../shared-modules/ec2"

    service_name = var.service_name
    subnet_range = "10.0.0.0/24"
    my_ip        = local.my_ip
    vpc_id       = module.vpc.vpc_id
    dynamodb_name = module.dynamodb.dynamodb_table_name
}