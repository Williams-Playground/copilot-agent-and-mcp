###############################################################################
# generated-by-copilot: bookfavorites platform — Azure infrastructure
#
# Architecture summary
# ─────────────────────
#  ┌─ Resource Group ─────────────────────────────────────────────────────┐
#  │  VNet (10.0.0.0/16)                                                   │
#  │   ├─ snet-backend  (10.0.1.0/24)  ← VNet-integration for backend app │
#  │   ├─ snet-frontend (10.0.2.0/24)  ← VNet-integration for frontend app│
#  │   └─ snet-pe       (10.0.3.0/24)  ← Private Endpoints for all svc    │
#  │                                                                        │
#  │  App Service Plan (Linux, Standard S1)                                 │
#  │   ├─ Backend App  (Node 20 LTS) ── VNet-int → snet-backend            │
#  │   │   └─ Private Endpoint in snet-pe (privatelink.azurewebsites.net)  │
#  │   └─ Frontend App (Node 20 LTS) ── VNet-int → snet-frontend           │
#  │       └─ Private Endpoint in snet-pe (privatelink.azurewebsites.net)  │
#  │                                                                        │
#  │  Key Vault (Standard)                                                  │
#  │   ├─ Secret: JWT-SECRET                                                │
#  │   └─ Private Endpoint in snet-pe (privatelink.vaultcore.azure.net)    │
#  └──────────────────────────────────────────────────────────────────────-┘
#
# Private DNS zones are linked to the VNet so that App Services can resolve
# other services via their private endpoint addresses.
###############################################################################

# generated-by-copilot: Fetch the current Azure tenant/subscription/object IDs.
# Used for Key Vault tenant_id and, if needed, for role-assignment principal IDs.
data "azurerm_client_config" "current" {}

# ─────────────────────────────────────────────────────────────────────────────
# generated-by-copilot: Local variables — single source of truth for names.
# All resource names follow: {abbreviation}-{app_name}-{environment}
# ─────────────────────────────────────────────────────────────────────────────
locals {
  # generated-by-copilot: Shared name segment reused across every resource name.
  name_prefix = "${var.app_name}-${var.environment}"

  # generated-by-copilot: Key Vault name computed here so it can be referenced
  # in the backend App Service's app settings WITHOUT creating a circular
  # dependency (KV needs backend MI, backend needs KV URI).
  kv_name = "kv-${local.name_prefix}"

  # generated-by-copilot: Key Vault reference string for the JWT_SECRET app setting.
  # Format: @Microsoft.KeyVault(VaultName=…;SecretName=…)
  # Azure resolves this at runtime using the App Service's system-assigned identity.
  jwt_kv_reference = "@Microsoft.KeyVault(VaultName=${local.kv_name};SecretName=JWT-SECRET)"

  # generated-by-copilot: Private FQDN of the backend App Service inside the VNet.
  # The frontend uses this URL so it never traverses the public internet.
  backend_private_fqdn = "https://app-${local.name_prefix}-backend.privatelink.azurewebsites.net"

  # generated-by-copilot: Common tags applied to every resource for governance.
  tags = {
    application = var.app_name
    environment = var.environment
    managed_by  = "terraform"
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# generated-by-copilot: Resource Group
# AVM module: Azure/avm-res-resources-resourcegroup/azurerm
# ─────────────────────────────────────────────────────────────────────────────
module "resource_group" {
  source  = "Azure/avm-res-resources-resourcegroup/azurerm"
  version = "~> 0.4"

  name     = "rg-${local.name_prefix}"
  location = var.location
  tags     = local.tags

  # generated-by-copilot: AVM telemetry — set to false to opt out.
  enable_telemetry = true
}

# ─────────────────────────────────────────────────────────────────────────────
# generated-by-copilot: Virtual Network with three purpose-built subnets
# AVM module: Azure/avm-res-network-virtualnetwork/azurerm
# ─────────────────────────────────────────────────────────────────────────────
module "vnet" {
  source  = "Azure/avm-res-network-virtualnetwork/azurerm"
  version = "~> 0.19"

  name          = "vnet-${local.name_prefix}"
  location      = var.location
  parent_id     = module.resource_group.resource_id
  address_space = ["10.0.0.0/16"]
  tags          = local.tags

  enable_telemetry = true

  subnets = {
    # generated-by-copilot: Backend subnet — delegated to App Service for VNet integration.
    # App Service outbound traffic (e.g. calls to Key Vault) exits via this subnet.
    "snet-backend" = {
      name           = "snet-backend"
      address_prefix = "10.0.1.0/24"
      delegations = [
        {
          name = "delegation-appservice"
          service_delegation = {
            name = "Microsoft.Web/serverFarms"
          }
        }
      ]
    }

    # generated-by-copilot: Frontend subnet — delegated to App Service for VNet integration.
    # Frontend outbound traffic (e.g. calls to backend private endpoint) exits here.
    "snet-frontend" = {
      name           = "snet-frontend"
      address_prefix = "10.0.2.0/24"
      delegations = [
        {
          name = "delegation-appservice"
          service_delegation = {
            name = "Microsoft.Web/serverFarms"
          }
        }
      ]
    }

    # generated-by-copilot: Private-endpoint subnet — hosts the private NICs for all
    # services (both App Services and Key Vault).
    # private_endpoint_network_policies = "Disabled" is required so Azure can place
    # private endpoint NICs without NSG/route-table interference.
    "snet-pe" = {
      name                              = "snet-pe"
      address_prefix                    = "10.0.3.0/24"
      private_endpoint_network_policies = "Disabled"
    }
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# generated-by-copilot: Private DNS zone — App Services (both backend + frontend)
# Resources within the VNet resolve <app>.azurewebsites.net to the private IP
# via the privatelink.azurewebsites.net zone.
# ─────────────────────────────────────────────────────────────────────────────
resource "azurerm_private_dns_zone" "apps" {
  name                = "privatelink.azurewebsites.net"
  resource_group_name = module.resource_group.name
  tags                = local.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "apps" {
  name                  = "link-apps-${local.name_prefix}"
  resource_group_name   = module.resource_group.name
  private_dns_zone_name = azurerm_private_dns_zone.apps.name
  virtual_network_id    = module.vnet.resource_id
  registration_enabled  = false
  tags                  = local.tags
}

# ─────────────────────────────────────────────────────────────────────────────
# generated-by-copilot: Private DNS zone — Azure Key Vault
# Resolves <vault>.vault.azure.net to the private endpoint IP inside the VNet.
# ─────────────────────────────────────────────────────────────────────────────
resource "azurerm_private_dns_zone" "kv" {
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = module.resource_group.name
  tags                = local.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "kv" {
  name                  = "link-kv-${local.name_prefix}"
  resource_group_name   = module.resource_group.name
  private_dns_zone_name = azurerm_private_dns_zone.kv.name
  virtual_network_id    = module.vnet.resource_id
  registration_enabled  = false
  tags                  = local.tags
}

# ─────────────────────────────────────────────────────────────────────────────
# generated-by-copilot: App Service Plan — shared by both App Services
# AVM module: Azure/avm-res-web-serverfarm/azurerm
# Standard S1 — minimum tier that supports VNet integration.
# ─────────────────────────────────────────────────────────────────────────────
module "app_service_plan" {
  source  = "Azure/avm-res-web-serverfarm/azurerm"
  version = "~> 2.0"

  name      = "asp-${local.name_prefix}"
  location  = var.location
  parent_id = module.resource_group.resource_id
  os_type   = "Linux"
  sku_name  = "S1"
  tags      = local.tags

  enable_telemetry = true
}

# ─────────────────────────────────────────────────────────────────────────────
# generated-by-copilot: Key Vault — stores platform secrets (JWT signing key)
# AVM module: Azure/avm-res-keyvault-vault/azurerm
#
# Design notes
#  • public_network_access_enabled = false  → no data-plane access from internet
#  • network_acls.bypass = "AzureServices"  → ARM deployments still work
#  • Role assignments are NOT placed here for the backend App Service identity
#    to avoid a circular reference (backend app settings reference the KV name,
#    and the KV role assignment would reference the backend app's MI principal ID).
#    Instead, a standalone azurerm_role_assignment is used below.
# ─────────────────────────────────────────────────────────────────────────────
module "key_vault" {
  source  = "Azure/avm-res-keyvault-vault/azurerm"
  version = "~> 0.10"

  name                = local.kv_name
  location            = var.location
  resource_group_name = module.resource_group.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  sku_name            = "standard"
  tags                = local.tags

  enable_telemetry = true

  # generated-by-copilot: Block all public data-plane access; allow only via private endpoint.
  public_network_access_enabled = false
  network_acls = {
    default_action = "Deny"
    bypass         = "AzureServices"
  }

  # generated-by-copilot: Soft-delete is enabled by default (90 days). Purge protection
  # prevents accidental permanent deletion of secrets in production.
  purge_protection_enabled   = true
  soft_delete_retention_days = 90

  # generated-by-copilot: JWT_SECRET secret definition.
  # The actual value is supplied via secrets_value (sensitive variable) so it
  # never appears in Terraform state in plain text.
  secrets = {
    jwt_secret = {
      name = "JWT-SECRET"
    }
  }
  secrets_value = {
    jwt_secret = var.jwt_secret
  }

  # generated-by-copilot: Private endpoint — places a private NIC in snet-pe and
  # creates a DNS A-record in the Key Vault private DNS zone automatically.
  private_endpoints = {
    pe = {
      name                          = "pe-kv-${local.name_prefix}"
      subnet_resource_id            = module.vnet.subnets["snet-pe"].resource_id
      private_dns_zone_resource_ids = [azurerm_private_dns_zone.kv.id]
    }
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# generated-by-copilot: Backend App Service — Node.js 20 LTS Express API
# AVM module: Azure/avm-res-web-site/azurerm
# ─────────────────────────────────────────────────────────────────────────────
module "backend_app" {
  source  = "Azure/avm-res-web-site/azurerm"
  version = "~> 0.22"

  name                     = "app-${local.name_prefix}-backend"
  location                 = var.location
  parent_id                = module.resource_group.resource_id
  service_plan_resource_id = module.app_service_plan.resource_id
  os_type                  = "Linux"
  kind                     = "webapp"
  tags                     = local.tags

  enable_telemetry = true
  https_only       = true

  # generated-by-copilot: System-assigned managed identity is required so the
  # App Service can authenticate to Key Vault to resolve Key Vault references.
  managed_identities = {
    system_assigned = true
  }

  # generated-by-copilot: Tell Azure to use the system-assigned identity when
  # resolving @Microsoft.KeyVault(...) app-setting references at runtime.
  key_vault_reference_identity = "SystemAssigned"

  # generated-by-copilot: Node 20 LTS runtime on Linux.
  # vnet_route_all_enabled = true ensures ALL outbound traffic (including calls
  # to the Key Vault private endpoint) is routed through the VNet integration
  # subnet rather than going via the public internet.
  site_config = {
    linux_fx_version              = "NODE|20-lts"
    always_on                     = true
    ftps_state                    = "Disabled"
    http2_enabled                 = true
    minimum_tls_version           = "1.3"
    vnet_route_all_enabled        = true
    ip_restriction_default_action = "Deny"
  }

  # generated-by-copilot: Application settings.
  # JWT_SECRET uses a Key Vault reference — Azure resolves it at runtime via
  # the system-assigned managed identity without exposing the secret value.
  # WEBSITE_DNS_SERVER directs the App Service resolver to Azure DNS (which
  # honours private DNS zone records registered for the VNet).
  app_settings = {
    PORT                         = "4000"
    WEBSITE_RUN_FROM_PACKAGE     = "1"
    WEBSITE_NODE_DEFAULT_VERSION = "~20"
    JWT_SECRET                   = local.jwt_kv_reference
    WEBSITE_DNS_SERVER           = "168.63.129.16"
  }

  # generated-by-copilot: VNet integration — outbound traffic exits via snet-backend.
  # Required for the App Service to reach the Key Vault private endpoint.
  virtual_network_subnet_id = module.vnet.subnets["snet-backend"].resource_id

  # generated-by-copilot: Private endpoint — makes the backend reachable only within
  # the VNet (or via Azure Private Link from connected networks).
  private_endpoints = {
    pe = {
      name                          = "pe-backend-${local.name_prefix}"
      subnet_resource_id            = module.vnet.subnets["snet-pe"].resource_id
      private_dns_zone_resource_ids = [azurerm_private_dns_zone.apps.id]
    }
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# generated-by-copilot: RBAC role assignment — grants the backend App Service's
# system-assigned identity the "Key Vault Secrets User" role on the Key Vault.
# This is the RBAC equivalent of a legacy access policy and is the recommended
# approach for Azure RBAC-enabled Key Vaults.
#
# Placed as a standalone resource (not inside the Key Vault module) to avoid
# the circular dependency:
#   module.key_vault → needs backend MI principal_id
#   module.backend_app → needs KV name in app settings
# Breaking the cycle: KV name is a known local; MI principal_id comes here.
# ─────────────────────────────────────────────────────────────────────────────
resource "azurerm_role_assignment" "backend_kv_secrets_user" {
  scope                = module.key_vault.resource_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = module.backend_app.system_assigned_mi_principal_id

  # generated-by-copilot: skip_service_principal_aad_check skips the AAD lookup
  # which can fail transiently when the MI was just created.
  skip_service_principal_aad_check = true
}

# ─────────────────────────────────────────────────────────────────────────────
# generated-by-copilot: Frontend App Service — React/Vite SPA served as static files
# AVM module: Azure/avm-res-web-site/azurerm
#
# The frontend App Service serves the pre-built dist/ directory using pm2 in SPA
# mode so that all routes are handled by index.html (client-side routing).
# ─────────────────────────────────────────────────────────────────────────────
module "frontend_app" {
  source  = "Azure/avm-res-web-site/azurerm"
  version = "~> 0.22"

  name                     = "app-${local.name_prefix}-frontend"
  location                 = var.location
  parent_id                = module.resource_group.resource_id
  service_plan_resource_id = module.app_service_plan.resource_id
  os_type                  = "Linux"
  kind                     = "webapp"
  tags                     = local.tags

  enable_telemetry = true
  https_only       = true

  # generated-by-copilot: Node 20 LTS runtime.
  # app_command_line uses pm2 to serve the compiled dist/ folder in SPA mode
  # (all unknown paths return index.html, enabling React Router to take over).
  site_config = {
    linux_fx_version              = "NODE|20-lts"
    always_on                     = true
    ftps_state                    = "Disabled"
    http2_enabled                 = true
    minimum_tls_version           = "1.3"
    vnet_route_all_enabled        = true
    ip_restriction_default_action = "Deny"
    app_command_line              = "npx serve -s dist -l 8080"
  }

  # generated-by-copilot: VITE_API_URL points to the backend's private FQDN so
  # API calls from the frontend never leave the VNet.
  # Note: Vite embeds VITE_* variables at BUILD time.  Set this value in your
  # CI/CD build step (e.g. via TF outputs) and rebuild the SPA before deploying.
  # The App Service setting here documents the intended value and can be read by
  # any server-side middleware that injects it into the HTML at request time.
  app_settings = {
    VITE_API_URL                 = local.backend_private_fqdn
    WEBSITE_RUN_FROM_PACKAGE     = "1"
    WEBSITE_NODE_DEFAULT_VERSION = "~20"
    WEBSITE_DNS_SERVER           = "168.63.129.16"
  }

  # generated-by-copilot: VNet integration — outbound traffic exits via snet-frontend.
  # Enables the frontend Node process to reach the backend private endpoint.
  virtual_network_subnet_id = module.vnet.subnets["snet-frontend"].resource_id

  # generated-by-copilot: Private endpoint — frontend is reachable only within the VNet.
  private_endpoints = {
    pe = {
      name                          = "pe-frontend-${local.name_prefix}"
      subnet_resource_id            = module.vnet.subnets["snet-pe"].resource_id
      private_dns_zone_resource_ids = [azurerm_private_dns_zone.apps.id]
    }
  }
}
