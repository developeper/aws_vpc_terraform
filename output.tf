output "module_vpc_id" {
  value = module.vpc.vpc_id
}

output "module_tgw_subnets" {
  value = module.vpc.tgw_subnets
}

output "module_private_subnets" {
  value = module.vpc.private_subnets
}