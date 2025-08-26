variable "service_name" {
    type        = string
    description = "Name of the service"
}

variable "subnet_range" {
    type        = string
    description = "The range of the subnet to create for the instance" 
}

variable "my_ip" {
    type        = string
    description = "My ip address" 
}

variable "vpc_id" {
    type        = string
    description = "The VPC ID where the instance will be deployed"
}

variable "dynamodb_name" {
    type        = string
    description = "The name of the DynamoDB table to be accessed by the instance"
}