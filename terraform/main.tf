# generated-by-copilot: Main infrastructure resources using Azure Verified Modules

# ---------------------------------------------------------------------------
# Resource Group
# ---------------------------------------------------------------------------
module "resource_group" {
  source  = "Azure/avm-res-resources-resourcegroup/azurerm"
  version = "0.4.0"

  name             = var.resource_group_name
  location         = var.location
  enable_telemetry = false
  tags             = var.tags
}

# ---------------------------------------------------------------------------
# Virtual Network with subnets for VNet integration and private endpoints
# ---------------------------------------------------------------------------
module "vnet" {
  source  = "Azure/avm-res-network-virtualnetwork/azurerm"
  version = "0.19.0"

  name             = "vnet-${var.app_name}"
  location         = var.location
  parent_id        = module.resource_group.resource_id
  address_space    = ["10.0.0.0/16"]
  enable_telemetry = false
  tags             = var.tags

  subnets = {
    apps = {
      name           = "snet-apps"
      address_prefix = "10.0.1.0/24"
      # generated-by-copilot: Delegation required for regional VNet integration
      delegations = [{
        name = "webapp-delegation"
        service_delegation = {
          name = "Microsoft.Web/serverFarms"
        }
      }]
    }
    endpoints = {
      name           = "snet-endpoints"
      address_prefix = "10.0.2.0/24"
      # generated-by-copilot: Disable network policies so private endpoints can be placed here
      private_endpoint_network_policies = "Disabled"
    }
  }
}

# ---------------------------------------------------------------------------
# Private DNS Zone for App Service private endpoints
# ---------------------------------------------------------------------------
resource "azurerm_private_dns_zone" "app_service" {
  name                = "privatelink.azurewebsites.net"
  resource_group_name = module.resource_group.name

  tags = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "app_service" {
  name                  = "pdns-link-${var.app_name}"
  resource_group_name   = module.resource_group.name
  private_dns_zone_name = azurerm_private_dns_zone.app_service.name
  virtual_network_id    = module.vnet.resource_id
  registration_enabled  = false

  tags = var.tags
}

# ---------------------------------------------------------------------------
# App Service Plan (Linux)
# ---------------------------------------------------------------------------
module "app_service_plan" {
  source  = "Azure/avm-res-web-serverfarm/azurerm"
  version = "2.0.7"

  name      = "asp-${var.app_name}"
  location  = var.location
  parent_id = module.resource_group.resource_id
  os_type   = "Linux"
  sku_name  = var.sku_name

  # generated-by-copilot: Zone balancing disabled for P1v3 – enable and use P2v3+ for HA
  zone_balancing_enabled = false
  worker_count           = 1
  enable_telemetry       = false
  tags                   = var.tags
}

# ---------------------------------------------------------------------------
# Backend App Service (Node.js 20)
# ---------------------------------------------------------------------------
module "backend_app" {
  source  = "Azure/avm-res-web-site/azurerm"
  version = "0.22.0"

  name                     = "app-backend-${var.app_name}"
  location                 = var.location
  parent_id                = module.resource_group.resource_id
  service_plan_resource_id = module.app_service_plan.resource_id
  kind                     = "webapp"
  os_type                  = "Linux"
  enable_telemetry         = false

  site_config = {
    application_stack = {
      node = {
        node_version = "20-lts"
      }
    }
  }

  app_settings = {
    NODE_ENV       = "production"
    WEBSITES_PORT  = "4000"
  }

  # generated-by-copilot: Disable public inbound access; all traffic via private endpoint
  public_network_access_enabled = false

  # generated-by-copilot: Route all outbound traffic through the VNet
  virtual_network_subnet_id = module.vnet.subnets["apps"].resource_id
  vnet_route_all_traffic    = true

  private_endpoints = {
    primary = {
      subnet_resource_id            = module.vnet.subnets["endpoints"].resource_id
      private_dns_zone_resource_ids = [azurerm_private_dns_zone.app_service.id]
    }
  }

  tags = var.tags
}

# ---------------------------------------------------------------------------
# Frontend App Service (Node.js 20, serves built React/Vite static assets)
# ---------------------------------------------------------------------------
module "frontend_app" {
  source  = "Azure/avm-res-web-site/azurerm"
  version = "0.22.0"

  name                     = "app-frontend-${var.app_name}"
  location                 = var.location
  parent_id                = module.resource_group.resource_id
  service_plan_resource_id = module.app_service_plan.resource_id
  kind                     = "webapp"
  os_type                  = "Linux"
  enable_telemetry         = false

  site_config = {
    application_stack = {
      node = {
        node_version = "20-lts"
      }
    }
  }

  app_settings = {
    NODE_ENV    = "production"
    BACKEND_URL = "https://${module.backend_app.resource_uri}"
  }

  # generated-by-copilot: Disable public inbound access; all traffic via private endpoint
  public_network_access_enabled = false

  # generated-by-copilot: Route all outbound traffic through the VNet
  virtual_network_subnet_id = module.vnet.subnets["apps"].resource_id
  vnet_route_all_traffic    = true

  private_endpoints = {
    primary = {
      subnet_resource_id            = module.vnet.subnets["endpoints"].resource_id
      private_dns_zone_resource_ids = [azurerm_private_dns_zone.app_service.id]
    }
  }

  tags = var.tags
}
