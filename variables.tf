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

variable "vpc1_cidr" {
  type        = string
  description = "CIDR range for VPC1."
}

variable "vpc2_cidr" {
  type        = string
  description = "CIDR range for VPC2."
}

variable "public_subnet_cidr" {
  type        = string
  description = "Public subnet CIDR in VPC1."
}

variable "private_subnet_cidr" {
  type        = string
  description = "Private subnet CIDR in VPC2."
}

variable "vpc1_private_subnet_cidr" {
  type        = string
  description = "Private subnet CIDR in VPC1."
}

variable "vpc2_public_subnet_cidr" {
  type        = string
  description = "Public subnet CIDR in VPC2."
}

variable "admin_cidr" {
  type        = string
  description = "Administrator public IP in CIDR notation"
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
