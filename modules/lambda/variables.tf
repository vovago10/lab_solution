variable "function_name" {
  type = string

}
variable "table_arn" {
     type = string
}
variable "table_name" {
     type = string 
}
variable "dynamodb_action" { 
    type = string
    }
variable "source_file" { 
    type = string
}
variable "context" { 
    type = any
    }