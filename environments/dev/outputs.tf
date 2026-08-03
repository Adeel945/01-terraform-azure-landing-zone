output "resource_group_name" {
  description = "The name of the deployed resource group."
  value       = module.resource_group.name
}

output "resource_group_id" {
  description = "The resource ID of the deployed resource group."
  value       = module.resource_group.id
}

output "virtual_network_name" {
  description = "The name of the deployed virtual network."
  value       = module.network.vnet_name
}

output "virtual_network_id" {
  description = "The resource ID of the deployed virtual network."
  value       = module.network.vnet_id
}

output "subnet_ids" {
  description = "A map of subnet names and IDs."
  value       = module.network.subnet_ids
}