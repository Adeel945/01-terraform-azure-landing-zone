variable "resource_group_name" {
  description = "The name of the resource group containing the network resources."
  type        = string
}

variable "location" {
  description = "The Azure region where the network resources will be deployed."
  type        = string
}

variable "vnet_name" {
  description = "The name of the virtual network."
  type        = string
}

variable "vnet_address_space" {
  description = "The address space assigned to the virtual network."
  type        = list(string)
}

variable "subnets" {
  description = "A map containing the subnet names and address prefixes."
  type = map(object({
    address_prefixes = list(string)
  }))
}

variable "tags" {
  description = "Tags to apply to the network resources."
  type        = map(string)
  default     = {}
}