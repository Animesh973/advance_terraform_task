
variable "environment" {
  type        = string
  description = "Deployment environment: dev or prod."

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be dev or prod."
  }
}

variable "aws_region" {
  type        = string
  description = "AWS region for this environment."
}

# VPC configuration 
variable "vpcs" {
  description = "VPC configurations for each VPC."

  type = map(object({
    cidr_block = string
  }))
}

# Subnet configuration 
variable "subnets" {
  description = "Public and private subnet configurations."

  type = map(object({
    vpc_key           = string
    cidr_block        = string
    availability_zone = string
    map_public_ip     = bool
  }))
}

variable "admin_cidr" {
  type        = string
  description = "Administrator public IP in CIDR notation."
}

variable "key_name" {
  type        = string
  description = "Existing EC2 key pair name in the selected AWS account and region."
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type for this environment."
}

variable "s3_bucket_name" {
  type        = string
  description = "S3 bucket the private EC2 instance is allowed to access."
}
