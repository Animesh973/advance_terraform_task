output "endpoint_id" {
  value = aws_vpc_endpoint.s3.id
}

output "endpoint_prefix_list_id" {
  value = aws_vpc_endpoint.s3.prefix_list_id
}
