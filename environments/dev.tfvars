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
subnets = {
  vpc1_public = {
    cidr_block        = "10.0.1.0/24"
    availability_zone = "ap-southeast-2a"
    public            = true
    map_public_ip     = true
    vpc_key           = "vpc1"
  }

  vpc1_private = {
    cidr_block        = "10.0.2.0/24"
    availability_zone = "ap-southeast-2a"
    public            = false
    map_public_ip     = false
    vpc_key           = "vpc1"
  }

  vpc2_private = {
    cidr_block        = "10.200.1.0/24"
    availability_zone = "ap-southeast-2a"
    public            = false
    map_public_ip     = false
    vpc_key           = "vpc2"
  }

  vpc2_public = {
    cidr_block        = "10.200.2.0/24"
    availability_zone = "ap-southeast-2a"
    public            = true
    map_public_ip     = true
    vpc_key           = "vpc2"
  }
}
key_name      = "devops-key"
instance_type = "t3.micro"

s3_bucket_name = "demo-bucket-vk-18"
