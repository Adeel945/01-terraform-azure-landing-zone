module "resource_group" {
  source = "../../modules/resource-group"

  name     = local.resource_group_name
  location = var.location
  tags     = local.common_tags
}

module "network" {
  source = "../../modules/network"

  resource_group_name = module.resource_group.name
  location            = module.resource_group.location
  vnet_name           = local.virtual_network_name
  vnet_address_space  = ["10.20.0.0/16"]
  subnets             = local.subnets
  tags                = local.common_tags
}