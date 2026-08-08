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

module "security" {
  source = "../../modules/security"

  resource_group_name   = module.resource_group.name
  location              = module.resource_group.location
  key_vault_name        = "kv-portfolio-dev-uks"
  managed_identity_name = "id-portfolio-dev-uks"
  tenant_id             = var.tenant_id
  tags                  = local.common_tags
}

resource "azurerm_subscription_policy_assignment" "require_tag_environment" {
  name                 = "require-environment-tag"
  display_name         = "Require Environment Tag"
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/1e30110a-5ceb-460c-a204-c1c3969c6d62"
  subscription_id      = "/subscriptions/${var.subscription_id}"

  parameters = jsonencode({
    tagName = {
      value = "Environment"
    }

    tagValue = {
      value = "dev"
    }
  })
}

module "monitoring" {
  source = "../../modules/monitoring"

  resource_group_name           = module.resource_group.name
  location                      = module.resource_group.location
  log_analytics_workspace_name  = "law-portfolio-dev-uks"
  action_group_name             = "ag-portfolio-dev-uks"
  action_group_short_name       = "agdev"
  subscription_id               = var.subscription_id
  alert_email                   = "adeelhussain93@gmail.com"
  tags                          = local.common_tags
}