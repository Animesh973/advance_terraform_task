environment = "dev"
aws_region  = "ap-southeast-2"

vpcs = {
  vpc1 = {
    cidr_block = "10.0.0.0/16"
  }

  vpc2 = {
    cidr_block = "10.200.0.0/16"
  }
}

public_subnet_cidr       = "10.0.1.0/24"
private_subnet_cidr      = "10.200.2.0/24"
vpc1_private_subnet_cidr = "10.0.2.0/24"
vpc2_public_subnet_cidr  = "10.200.1.0/24"

key_name      = "devops-key"
instance_type = "t3.micro"

s3_bucket_name = "demo-bucket-vk-18"
