locals {
  resource_group_name  = "rg-${var.project_name}-platform-${var.environment}-uks"
  virtual_network_name = "vnet-${var.project_name}-${var.environment}-uks"

  common_tags = {
    Environment = var.environment
    Project     = "Azure Landing Zone"
    ManagedBy   = "Terraform"
    Owner       = "Adeel"
    CostCentre  = "Portfolio"
    Repository  = "01-terraform-azure-landing-zone"
  }

  subnets = {
    "snet-web-${var.environment}-uks" = {
      address_prefixes = ["10.20.10.0/24"]
    }

    "snet-app-${var.environment}-uks" = {
      address_prefixes = ["10.20.20.0/24"]
    }

    "snet-data-${var.environment}-uks" = {
      address_prefixes = ["10.20.30.0/24"]
    }
  }
}