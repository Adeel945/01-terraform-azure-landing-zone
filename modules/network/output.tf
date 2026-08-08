output "vnet_name" {
  description = "The name of the deployed virtual network."
  value       = azurerm_virtual_network.this.name
}

output "vnet_id" {
  description = "The resource ID of the deployed virtual network."
  value       = azurerm_virtual_network.this.id
}

output "subnet_ids" {
  description = "A map of subnet names and their resource IDs."
  value = {
    for name, subnet in azurerm_subnet.this :
    name => subnet.id
  }
}

output "network_security_group_ids" {
  description = "A map of network security group names and their resource IDs."
  value = {
    for name, nsg in azurerm_network_security_group.this :
    name => nsg.id
  }
}

output "route_table_ids" {
  description = "A map of route table names and their resource IDs."
  value = {
    for name, rt in azurerm_route_table.this :
    name => rt.id
  }
}