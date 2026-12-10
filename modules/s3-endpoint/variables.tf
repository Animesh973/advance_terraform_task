
variable "vpc_id" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "route_table_ids" {
  type = list(string)
}

variable "tags" {
  type    = map(string)
  default = {}
}
