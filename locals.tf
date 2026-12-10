locals {
  common_tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }

  # The existing EC2 private IP pattern from the saved DEV and PROD files:
  # reserve host number 10 in each configured subnet.
  bastion_private_ip = cidrhost(var.public_subnet_cidr, 10)
  vpc1_private_ip    = cidrhost(var.vpc1_private_subnet_cidr, 10)
  vpc2_private_ip    = cidrhost(var.private_subnet_cidr, 10)

  bastion_source_cidr      = "${local.bastion_private_ip}/32"
  vpc1_private_source_cidr = "${local.vpc1_private_ip}/32"

  # One map drives all subnet-to-route-table associations.
  route_table_associations = {
    vpc1_public = {
      subnet_id      = module.public_subnet.subnet_id
      route_table_id = module.public_route_table.route_table_id
    }
    vpc1_private = {
      subnet_id      = module.private_subnet_vpc1.subnet_id
      route_table_id = module.vpc1_private_route_table.route_table_id
    }
    vpc2_public = {
      subnet_id      = module.public_subnet_vpc2.subnet_id
      route_table_id = module.vpc2_public_route_table.route_table_id
    }
    vpc2_private = {
      subnet_id      = module.private_subnet.subnet_id
      route_table_id = module.private_route_table.route_table_id
    }
  }
}
