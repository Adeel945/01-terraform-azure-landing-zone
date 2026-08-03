output "name" {
  description = "The name of the deployed resource group."
  value       = azurerm_resource_group.this.name
}

output "id" {
  description = "The ID of the deployed resource group."
  value       = azurerm_resource_group.this.id
}

output "location" {
  description = "The Azure region of the deployed resource group."
  value       = azurerm_resource_group.this.location
}