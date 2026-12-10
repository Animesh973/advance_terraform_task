output "environment" {
  value = var.environment
}

output "aws_region" {
  value = var.aws_region
}

output "vpc1_id" {
  value = module.vpc["vpc1"].vpc_id
}

output "vpc2_id" {
  value = module.vpc["vpc2"].vpc_id
}

output "vpc1_cidr" {
  value = module.vpc["vpc1"].vpc_cidr
}

output "vpc2_cidr" {
  value = module.vpc["vpc2"].vpc_cidr
}

output "vpc1_public_subnet_id" {
  value = module.subnet["vpc1_public"].subnet_id
}

output "vpc1_private_subnet_id" {
  value = module.subnet["vpc1_private"].subnet_id
}

output "vpc2_public_subnet_id" {
  value = module.subnet["vpc2_public"].subnet_id
}

output "vpc2_private_subnet_id" {
  value = module.subnet["vpc2_private"].subnet_id
}

output "internet_gateway_id" {
  value = module.internet_gateway["vpc1"].igw_id
}

output "vpc2_internet_gateway_id" {
  value = module.internet_gateway["vpc2"].igw_id
}

output "public_route_table_id" {
  value = module.route_table["vpc1_public"].route_table_id
}

output "private_route_table_id" {
  value = module.route_table["vpc2_private"].route_table_id
}

output "bastion_security_group_id" {
  value = module.public_sg.security_group_id
}

output "private_security_group_id" {
  value = module.private_sg.security_group_id
}

output "vpc_peering_connection_id" {
  value = module.vpc_peering.peering_connection_id
}

output "vpc_peering_status" {
  value = module.vpc_peering.peering_status
}

output "bastion_instance_id" {
  value = module.bastion_ec2.instance_id
}

output "bastion_public_ip" {
  value = module.bastion_ec2.public_ip
}

output "bastion_private_ip" {
  value = module.bastion_ec2.private_ip
}

output "private_instance_id" {
  value = module.private_ec2.instance_id
}

output "private_instance_ip" {
  value = module.private_ec2.private_ip
}

output "vpc1_private_instance_ip" {
  value = module.vpc1_private_ec2.private_ip
}

output "vpc1_nat_gateway_id" {
  value = module.nat["vpc1"].nat_gateway_id
}

output "vpc1_nat_public_ip" {
  value = module.nat["vpc1"].nat_public_ip
}

output "vpc2_nat_gateway_id" {
  value = module.nat["vpc2_nat"].nat_gateway_id
}

output "vpc2_nat_public_ip" {
  value = module.nat["vpc2_nat"].nat_public_ip
}
