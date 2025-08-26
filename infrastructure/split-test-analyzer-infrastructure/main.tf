module "dynamodb" {
    source = "../shared-modules/dynamodb"

    service_name = var.service_name
}

module "lambda" {
    source = "../shared-modules/lambda"

    service_name  = var.service_name
    dynamodb_arn  = module.dynamodb.dynamodb_arn
    sqs_queue_arn = module.sqs.sqs_queue_arn
    dynamodb_table_name = module.dynamodb.dynamodb_table_name
}

module "sqs" {
    source = "../shared-modules/sqs"

    service_name = "${var.service_name}-data"
}

module "api_gateway" {
    source = "../shared-modules/api-gateway"

    service_name          = var.service_name
    sqs_queue_id          = module.sqs.sqs_queue_id
    sqs_queue_arn         = module.sqs.sqs_queue_arn
}