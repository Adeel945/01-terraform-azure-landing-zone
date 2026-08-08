variable "resource_group_name" {
  description = "Resource group name for security resources."
  type        = string
}

variable "location" {
  description = "Azure region for security resources."
  type        = string
}

variable "key_vault_name" {
  description = "Name of the Azure Key Vault."
  type        = string
}

variable "managed_identity_name" {
  description = "Name of the user-assigned managed identity."
  type        = string
}

variable "tenant_id" {
  description = "Azure tenant ID."
  type        = string
}

variable "tags" {
  description = "Tags applied to security resources."
  type        = map(string)
  default     = {}
}