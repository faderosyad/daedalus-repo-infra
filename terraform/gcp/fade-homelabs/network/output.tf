output "network_name" {
  value = module.vpc.network_name
}

output "network_self_link" {
  value = module.vpc.network_self_link
}

output "subnets_ips" {
  value     = module.vpc.subnets_ips
  sensitive = true
}

output "subnets" {
  value     = module.vpc.subnets
  sensitive = true
}

output "subnets_regions" {
  value = module.vpc.subnets_regions
}

output "subnets_names" {
  value = module.vpc.subnets_names
}

output "subnets_secondary_ranges" {
  value     = module.vpc.subnets_secondary_ranges
  sensitive = true
}
