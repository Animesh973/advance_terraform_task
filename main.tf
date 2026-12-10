# VPC MODULES
module "vpc" {
  source   = "./modules/vpc"
  for_each = var.vpcs

  vpc_name    = "${var.environment}-${each.key}"
  cidr_block  = each.value.cidr_block
  environment = var.environment
}
#Moved old Vpc to New Vpc
moved {
  from = module.vpc1
  to   = module.vpc["vpc1"]
}

moved {
  from = module.vpc2
  to   = module.vpc["vpc2"]
}
# DATA SOURCES
data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}
# SUBNET MODULES
module "subnet" {
  source   = "./modules/subnet"
  for_each = var.subnets

  vpc_id            = module.vpc[each.value.vpc_key].vpc_id
  subnet_name       = "${var.environment}-${each.key}"
  cidr_block        = each.value.cidr_block
  availability_zone = each.value.availability_zone
  map_public_ip     = each.value.map_public_ip
  environment       = var.environment
}
#SUBNET MODULE STATE MIGRATION

moved {
  from = module.public_subnet
  to   = module.subnet["vpc1_public"]
}

moved {
  from = module.private_subnet_vpc1
  to   = module.subnet["vpc1_private"]
}

moved {
  from = module.public_subnet_vpc2
  to   = module.subnet["vpc2_public"]
}

moved {
  from = module.private_subnet
  to   = module.subnet["vpc2_private"]
}

# INTERNET GATEWAYS
module "internet_gateway" {
  source      = "./modules/internet-gateway"
  for_each    = local.internet_gateways
  vpc_id      = module.vpc[each.value.vpc_key].vpc_id
  igw_name    = each.value.name
  environment = var.environment
}
# ROUTE TABLES
module "route_table" {
  source   = "./modules/route-table"
  for_each = local.route_tables

  vpc_id           = module.vpc[each.value.vpc_key].vpc_id
  route_table_name = each.value.name
  environment      = var.environment
}

# ROUTE TABLE ASSOCIATIONS
resource "aws_route_table_association" "this" {
  for_each = local.route_table_associations

  subnet_id      = each.value.subnet_id
  route_table_id = each.value.route_table_id
}

# Preserve existing route table association state addresses.

moved {
  from = aws_route_table_association.public
  to   = aws_route_table_association.this["vpc1_public"]
}

moved {
  from = aws_route_table_association.vpc1_private
  to   = aws_route_table_association.this["vpc1_private"]
}

moved {
  from = aws_route_table_association.vpc2_public
  to   = aws_route_table_association.this["vpc2_public"]
}

moved {
  from = aws_route_table_association.private
  to   = aws_route_table_association.this["vpc2_private"]
}

# INTERNET ROUTES

resource "aws_route" "public_internet" {
  route_table_id         = module.route_table["vpc1_public"].route_table_id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = module.internet_gateway["vpc1"].igw_id
}

resource "aws_route" "vpc2_public_internet" {
  route_table_id         = module.route_table["vpc2_public"].route_table_id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = module.internet_gateway["vpc2"].igw_id
}
# NAT GATEWAYS

module "nat" {
  source           = "./modules/nat-gateway"
  for_each         = local.nat_gateways
  subnet_id        = module.subnet[each.value.subnet_key].subnet_id
  nat_gateway_name = each.value.name
  environment      = var.environment
}

resource "aws_route" "vpc1_private_internet" {
  route_table_id         = module.route_table["vpc1_private"].route_table_id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = module.nat["vpc1"].nat_gateway_id
}

resource "aws_route" "vpc2_private_internet" {
  route_table_id         = module.route_table["vpc2_private"].route_table_id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = module.nat["vpc2_nat"].nat_gateway_id
}
# SECURITY GROUPS

module "public_sg" {
  source                     = "./modules/security-group"
  vpc_id                     = module.vpc["vpc1"].vpc_id
  security_group_name        = "${var.environment}-bastion-sg"
  security_group_description = "Allow SSH from administrator"
  environment                = var.environment
  ssh_source_cidr            = var.admin_cidr
}

module "private_sg" {
  source                     = "./modules/security-group"
  vpc_id                     = module.vpc["vpc2"].vpc_id
  security_group_name        = "${var.environment}-private-sg"
  security_group_description = "Allow SSH from the VPC1 bastion"
  environment                = var.environment
  ssh_source_cidr            = local.bastion_source_cidr
}

module "vpc1_private_sg" {
  source                     = "./modules/security-group"
  vpc_id                     = module.vpc["vpc1"].vpc_id
  security_group_name        = "${var.environment}-vpc1-private-sg"
  security_group_description = "Allow SSH from the VPC1 bastion"
  ssh_source_cidr            = local.bastion_source_cidr
  environment                = var.environment
}

resource "aws_vpc_security_group_ingress_rule" "vpc1_private_to_vpc2" {
  security_group_id = module.private_sg.security_group_id

  description = "Allow SSH from VPC1 private EC2"
  ip_protocol = "tcp"
  from_port   = 22
  to_port     = 22
  cidr_ipv4   = local.vpc1_private_source_cidr

  lifecycle {
    create_before_destroy = true
  }
}
# VPC PEERING

module "vpc_peering" {
  source           = "./modules/vpc-peering"
  requester_vpc_id = module.vpc["vpc1"].vpc_id
  accepter_vpc_id  = module.vpc["vpc2"].vpc_id
  peering_name     = "${var.environment}-vpc-peering"
  environment      = var.environment
}

resource "aws_route" "vpc1_private_to_vpc2" {
  route_table_id            = module.route_table["vpc1_private"].route_table_id
  destination_cidr_block    = var.vpcs["vpc2"].cidr_block
  vpc_peering_connection_id = module.vpc_peering.peering_connection_id
}

resource "aws_route" "vpc2_to_vpc1" {
  route_table_id            = module.route_table["vpc2_private"].route_table_id
  destination_cidr_block    = var.vpcs["vpc1"].cidr_block
  vpc_peering_connection_id = module.vpc_peering.peering_connection_id
}

resource "aws_route" "vpc1-to-vpc2" {
  route_table_id            = module.route_table["vpc1_public"].route_table_id
  destination_cidr_block    = var.vpcs["vpc2"].cidr_block
  vpc_peering_connection_id = module.vpc_peering.peering_connection_id
}

# EC2 INSTANCE

module "bastion_ec2" {
  source        = "./modules/ec2"
  ami_id        = data.aws_ami.ubuntu.id
  instance_name = "${var.environment}-bastion"
  instance_type = var.instance_type

  subnet_id         = module.subnet["vpc1_public"].subnet_id
  security_group_id = module.public_sg.security_group_id

  key_name            = var.key_name
  private_ip          = local.bastion_private_ip
  associate_public_ip = true
  environment         = var.environment
}

module "vpc1_private_ec2" {
  source        = "./modules/ec2"
  ami_id        = data.aws_ami.ubuntu.id
  instance_name = "${var.environment}-vpc1-private-ec2"
  instance_type = var.instance_type

  subnet_id         = module.subnet["vpc1_private"].subnet_id
  security_group_id = module.vpc1_private_sg.security_group_id

  key_name            = var.key_name
  private_ip          = local.vpc1_private_ip
  associate_public_ip = false
  environment         = var.environment
}

module "private_ec2" {
  source        = "./modules/ec2"
  ami_id        = data.aws_ami.ubuntu.id
  instance_name = "${var.environment}-private-ec2"
  instance_type = var.instance_type

  subnet_id            = module.subnet["vpc2_private"].subnet_id
  security_group_id    = module.private_sg.security_group_id
  key_name             = var.key_name
  private_ip           = local.vpc2_private_ip
  associate_public_ip  = false
  iam_instance_profile = aws_iam_instance_profile.vpc2_s3_profile.name
  environment          = var.environment
}

# S3 GATEWAY ENDPOINT

module "s3_endpoint" {
  source = "./modules/s3-endpoint"

  vpc_id          = module.vpc["vpc2"].vpc_id
  aws_region      = var.aws_region
  route_table_ids = [module.route_table["vpc2_private"].route_table_id]

  tags = local.common_tags
}
# EC2 S3 IAM ROLE

resource "aws_iam_role" "vpc2_s3_role" {
  name = "${var.environment}-vpc2-s3-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy" "vpc2_s3_policy" {
  name = "${var.environment}-vpc2-s3-policy"
  role = aws_iam_role.vpc2_s3_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "s3:ListBucket",
        "s3:GetObject",
        "s3:PutObject"
      ]
      Resource = [
        "arn:aws:s3:::${var.s3_bucket_name}",
        "arn:aws:s3:::${var.s3_bucket_name}/*"
      ]
    }]
  })
}

resource "aws_iam_instance_profile" "vpc2_s3_profile" {
  name = "${var.environment}-vpc2-s3-profile"
  role = aws_iam_role.vpc2_s3_role.name
}
