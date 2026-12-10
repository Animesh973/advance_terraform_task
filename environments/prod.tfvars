environment = "prod"
aws_region  = "ap-southeast-2"

vpc1_cidr = "10.20.0.0/16"
vpc2_cidr = "10.220.0.0/16"

public_subnet_cidr       = "10.20.1.0/24"
private_subnet_cidr      = "10.220.2.0/24"
vpc1_private_subnet_cidr = "10.20.2.0/24"
vpc2_public_subnet_cidr  = "10.220.1.0/24"

key_name      = "devops-key"
instance_type = "t3.micro"

s3_bucket_name = "demo-bucket-vk-18"
