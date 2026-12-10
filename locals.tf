
locals {
  common_tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }

  bastion_private_ip = cidrhost(var.subnets["vpc1_public"].cidr_block, 10)
  vpc1_private_ip    = cidrhost(var.subnets["vpc1_private"].cidr_block, 10)
  vpc2_private_ip    = cidrhost(var.subnets["vpc2_private"].cidr_block, 10)

  bastion_source_cidr      = "${local.bastion_private_ip}/32"
  vpc1_private_source_cidr = "${local.vpc1_private_ip}/32"

  route_table_associations = {
    vpc1_public = {
      subnet_id      = module.subnet["vpc1_public"].subnet_id
      route_table_id = module.route_table["vpc1_public"].route_table_id
    }

    vpc1_private = {
      subnet_id      = module.subnet["vpc1_private"].subnet_id
      route_table_id = module.route_table["vpc1_private"].route_table_id
    }

    vpc2_public = {
      subnet_id      = module.subnet["vpc2_public"].subnet_id
      route_table_id = module.route_table["vpc2_public"].route_table_id
    }

    vpc2_private = {
      subnet_id      = module.subnet["vpc2_private"].subnet_id
      route_table_id = module.route_table["vpc2_private"].route_table_id
    }
  }
  internet_gateways = {
    vpc1 = {
      vpc_key = "vpc1"
      name    = "${var.environment}-vpc1-igw"
    }
    vpc2 = {
      vpc_key = "vpc2"
      name    = "${var.environment}-vpc2-igw"
    }
  }
  route_tables = {
    vpc1_public = {
      vpc_key = "vpc1"
      name    = "${var.environment}-vpc1-public-rt"
    }
    vpc1_private = {
      vpc_key = "vpc1"
      name    = "${var.environment}-vpc1-private-rt"
    }
    vpc2_public = {
      vpc_key = "vpc2"
      name    = "${var.environment}-vpc2-public-rt"
    }
    vpc2_private = {
      vpc_key = "vpc2"
      name    = "${var.environment}-vpc2-private-rt"
    }

  }

  nat_gateways = {
    vpc1 = {
      subnet_key = "vpc1_public"
      name       = "${var.environment}-vpc1-nat"
    }
    vpc2_nat = {
      subnet_key = "vpc2_public"
      name       = "${var.environment}-vpc2-nat"
    }
  }
}
