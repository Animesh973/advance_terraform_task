# -------------------- VPCs --------------------

module "vpc1" {
  source      = "./modules/vpc"
  vpc_name    = "${var.environment}-vpc1"
  cidr_block  = var.vpc1_cidr
  environment = var.environment
}

module "vpc2" {
  source      = "./modules/vpc"
  vpc_name    = "${var.environment}-vpc2"
  cidr_block  = var.vpc2_cidr
  environment = var.environment
}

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

# -------------------- Subnets --------------------

module "public_subnet" {
  source            = "./modules/subnet"
  vpc_id            = module.vpc1.vpc_id
  subnet_name       = "${var.environment}-public-subnet"
  cidr_block        = var.public_subnet_cidr
  availability_zone = data.aws_availability_zones.available.names[0]
  map_public_ip     = true
  environment       = var.environment
}

module "private_subnet_vpc1" {
  source            = "./modules/subnet"
  vpc_id            = module.vpc1.vpc_id
  subnet_name       = "${var.environment}-private-subnet-vpc1"
  cidr_block        = var.vpc1_private_subnet_cidr
  availability_zone = data.aws_availability_zones.available.names[0]
  map_public_ip     = false
  environment       = var.environment
}

module "public_subnet_vpc2" {
  source            = "./modules/subnet"
  vpc_id            = module.vpc2.vpc_id
  subnet_name       = "${var.environment}-public-subnet-vpc2"
  cidr_block        = var.vpc2_public_subnet_cidr
  availability_zone = data.aws_availability_zones.available.names[0]
  map_public_ip     = true
  environment       = var.environment
}

module "private_subnet" {
  source            = "./modules/subnet"
  vpc_id            = module.vpc2.vpc_id
  subnet_name       = "${var.environment}-private-subnet"
  cidr_block        = var.private_subnet_cidr
  availability_zone = data.aws_availability_zones.available.names[0]
  map_public_ip     = false
  environment       = var.environment
}

# -------------------- Internet Gateways --------------------

module "internet_gateway" {
  source      = "./modules/internet-gateway"
  vpc_id      = module.vpc1.vpc_id
  igw_name    = "${var.environment}-igw"
  environment = var.environment
}

module "vpc2_igw" {
  source      = "./modules/internet-gateway"
  vpc_id      = module.vpc2.vpc_id
  igw_name    = "${var.environment}-igw-vpc2"
  environment = var.environment
}

# -------------------- Route Tables --------------------

module "public_route_table" {
  source           = "./modules/route-table"
  vpc_id           = module.vpc1.vpc_id
  route_table_name = "${var.environment}-public-rt"
  environment      = var.environment
}

module "vpc1_private_route_table" {
  source           = "./modules/route-table"
  vpc_id           = module.vpc1.vpc_id
  route_table_name = "${var.environment}-vpc1-private-rt"
  environment      = var.environment
}

module "vpc2_public_route_table" {
  source           = "./modules/route-table"
  vpc_id           = module.vpc2.vpc_id
  route_table_name = "${var.environment}-vpc2-public-rt"
  environment      = var.environment
}

module "private_route_table" {
  source           = "./modules/route-table"
  vpc_id           = module.vpc2.vpc_id
  route_table_name = "${var.environment}-private-rt"
  environment      = var.environment
}

# for_each creates all four associations
resource "aws_route_table_association" "this" {
  for_each = local.route_table_associations

  subnet_id      = each.value.subnet_id
  route_table_id = each.value.route_table_id
}

# Keep existing state addresses when moving from the old root configuration.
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

resource "aws_route" "public_internet" {
  route_table_id         = module.public_route_table.route_table_id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = module.internet_gateway.igw_id
}

resource "aws_route" "vpc2_public_internet" {
  route_table_id         = module.vpc2_public_route_table.route_table_id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = module.vpc2_igw.igw_id
}

# -------------------- NAT Gateways --------------------

module "vpc1_nat" {
  source           = "./modules/nat-gateway"
  subnet_id        = module.public_subnet.subnet_id
  nat_gateway_name = "${var.environment}-vpc1-nat"
  environment      = var.environment

  depends_on = [aws_route.public_internet]
}

module "vpc2_nat" {
  source           = "./modules/nat-gateway"
  subnet_id        = module.public_subnet_vpc2.subnet_id
  nat_gateway_name = "${var.environment}-vpc2-nat"
  environment      = var.environment

  depends_on = [aws_route.vpc2_public_internet]
}

resource "aws_route" "vpc1_private_internet" {
  route_table_id         = module.vpc1_private_route_table.route_table_id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = module.vpc1_nat.nat_gateway_id
}

resource "aws_route" "vpc2_private_internet" {
  route_table_id         = module.private_route_table.route_table_id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = module.vpc2_nat.nat_gateway_id
}

# -------------------- Security Groups --------------------

module "public_sg" {
  source                     = "./modules/security-group"
  vpc_id                     = module.vpc1.vpc_id
  security_group_name        = "${var.environment}-bastion-sg"
  security_group_description = "Allow SSH from administrator"
  environment                = var.environment
  ssh_source_cidr            = var.admin_cidr
}

module "private_sg" {
  source                     = "./modules/security-group"
  vpc_id                     = module.vpc2.vpc_id
  security_group_name        = "${var.environment}-private-sg"
  security_group_description = "Allow SSH from the VPC1 bastion"
  environment                = var.environment
  ssh_source_cidr            = local.bastion_source_cidr
}

module "vpc1_private_sg" {
  source                     = "./modules/security-group"
  vpc_id                     = module.vpc1.vpc_id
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
    # Allows a replacement rule to be created before the old rule is removed.
    create_before_destroy = true
  }
}

# -------------------- VPC Peering --------------------

module "vpc_peering" {
  source           = "./modules/vpc-peering"
  requester_vpc_id = module.vpc1.vpc_id
  accepter_vpc_id  = module.vpc2.vpc_id
  peering_name     = "${var.environment}-vpc-peering"
  environment      = var.environment
}

resource "aws_route" "vpc1_private_to_vpc2" {
  route_table_id            = module.vpc1_private_route_table.route_table_id
  destination_cidr_block    = var.vpc2_cidr
  vpc_peering_connection_id = module.vpc_peering.peering_connection_id
}

resource "aws_route" "vpc2_to_vpc1" {
  route_table_id            = module.private_route_table.route_table_id
  destination_cidr_block    = var.vpc1_cidr
  vpc_peering_connection_id = module.vpc_peering.peering_connection_id
}

resource "aws_route" "vpc1-to-vpc2" {
  route_table_id            = module.public_route_table.route_table_id
  destination_cidr_block    = var.vpc2_cidr
  vpc_peering_connection_id = module.vpc_peering.peering_connection_id
}

# -------------------- EC2 Instances --------------------

module "bastion_ec2" {
  source        = "./modules/ec2"
  ami_id        = data.aws_ami.ubuntu.id
  instance_name = "${var.environment}-bastion"
  instance_type = var.instance_type

  subnet_id         = module.public_subnet.subnet_id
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

  subnet_id         = module.private_subnet_vpc1.subnet_id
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

  subnet_id            = module.private_subnet.subnet_id
  security_group_id    = module.private_sg.security_group_id
  key_name             = var.key_name
  private_ip           = local.vpc2_private_ip
  associate_public_ip  = false
  iam_instance_profile = aws_iam_instance_profile.vpc2_s3_profile.name
  environment          = var.environment
}

# -------------------- S3 Gateway Endpoint --------------------


module "s3_endpoint" {
  source = "./modules/s3-endpoint"

  vpc_id          = module.vpc2.vpc_id
  aws_region      = var.aws_region
  route_table_ids = [module.private_route_table.route_table_id]

  tags = local.common_tags
}

# -------------------- EC2 S3 IAM Role --------------------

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
  # lifecycle {
  #   prevent_destroy = true
  # }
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
