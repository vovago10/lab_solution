module "base_label" {
  source    = "cloudposse/label/null"
  version   = "0.25.0"
  namespace = "lpnu"
  stage     = "dev"
}

module "dynamodb_courses" {
  source     = "./modules/dynamodb"
  table_name = "courses"
  hash_key   = "id"
  context    = module.base_label.context
}

module "dynamodb_authors" {
  source     = "./modules/dynamodb"
  table_name = "authors"
  hash_key   = "id"
  context    = module.base_label.context
}

locals {
  lambdas = {
    "get-all-authors" = {
      table_arn  = module.dynamodb_authors.table_arn
      table_name = module.dynamodb_authors.table_name
      action     = "dynamodb:Scan"
    }
    "get-all-courses" = {
      table_arn  = module.dynamodb_courses.table_arn
      table_name = module.dynamodb_courses.table_name
      action     = "dynamodb:Scan"
    }
    "get-course" = {
      table_arn  = module.dynamodb_courses.table_arn
      table_name = module.dynamodb_courses.table_name
      action     = "dynamodb:GetItem"
    }
    "save-course" = {
      table_arn  = module.dynamodb_courses.table_arn
      table_name = module.dynamodb_courses.table_name
      action     = "dynamodb:PutItem"
    }
    "update-course" = {
      table_arn  = module.dynamodb_courses.table_arn
      table_name = module.dynamodb_courses.table_name
      action     = "dynamodb:PutItem"
    }
    "delete-course" = {
      table_arn  = module.dynamodb_courses.table_arn
      table_name = module.dynamodb_courses.table_name
      action     = "dynamodb:DeleteItem"
    }
  }
}

module "lambda_functions" {
  source   = "./modules/lambda"
  for_each = local.lambdas

  function_name   = each.key
  table_arn       = each.value.table_arn
  table_name      = each.value.table_name
  dynamodb_action = each.value.action
  source_file     = "${path.root}/functions/${each.key}.js"
  context         = module.base_label.context
}
module "monitoring" {
  source = "./modules/monitoring"

  context     = module.base_label.context
  alert_email = "v.rozhko07@gmail.com" 
  
  slack_webhook_url = var.slack_webhook_url
  lambda_function_names = {
    for k, v in module.lambda_functions : k => v.function_name
  }
}