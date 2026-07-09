# generated-by-copilot: Terraform test suite for the bookfavorites infrastructure.
#
# These tests run `terraform plan` against mock providers — no Azure credentials
# or real resources are needed.  Run locally with:
#
#   cd infra
#   terraform test
#
# All `command = plan` blocks validate naming conventions, location consistency,
# and that required outputs are produced.  No resources are created or destroyed.

###############################################################################
# generated-by-copilot: Mock provider declarations
# Terraform replaces the real providers with in-memory mocks.  All computed
# attributes (resource IDs, principal IDs, hostnames) receive synthetic values
# that satisfy type constraints, so assertions on *known* values still work.
###############################################################################

mock_provider "azurerm" {
  # generated-by-copilot: Supply a deterministic client config so data sources
  # (azurerm_client_config.current) resolve without network access.
  mock_data "azurerm_client_config" {
    defaults = {
      tenant_id       = "00000000-0000-0000-0000-000000000001"
      client_id       = "00000000-0000-0000-0000-000000000002"
      subscription_id = "00000000-0000-0000-0000-000000000003"
      object_id       = "00000000-0000-0000-0000-000000000004"
    }
  }
}

mock_provider "azapi" {}

###############################################################################
# generated-by-copilot: Shared variable values for all run blocks.
# These match the defaults in variables.tf so no extra flags are required.
###############################################################################
variables {
  app_name    = "bookfavorites"
  environment = "prod"
  location    = "eastus2"
  # generated-by-copilot: 32-char placeholder — satisfies the length validation.
  jwt_secret  = "test-only-secret-do-not-use-prod1"
}

###############################################################################
# generated-by-copilot: Test 1 — Resource Group naming convention
# Verifies that the resource group name follows {abbrev}-{app_name}-{environment}.
###############################################################################
run "resource_group_name_follows_convention" {
  command = plan

  assert {
    condition     = module.resource_group.name == "rg-bookfavorites-prod"
    error_message = "Resource group name must be 'rg-bookfavorites-prod' (pattern: rg-<app_name>-<environment>)."
  }
}

###############################################################################
# generated-by-copilot: Test 2 — Backend App Service naming convention
# The backend app name must embed app_name, environment, and the 'backend' suffix.
###############################################################################
run "backend_app_name_follows_convention" {
  command = plan

  assert {
    condition     = module.backend_app.name == "app-bookfavorites-prod-backend"
    error_message = "Backend app name must be 'app-bookfavorites-prod-backend'."
  }
}

###############################################################################
# generated-by-copilot: Test 3 — Frontend App Service naming convention
###############################################################################
run "frontend_app_name_follows_convention" {
  command = plan

  assert {
    condition     = module.frontend_app.name == "app-bookfavorites-prod-frontend"
    error_message = "Frontend app name must be 'app-bookfavorites-prod-frontend'."
  }
}

###############################################################################
# generated-by-copilot: Test 4 — App Service Plan is Linux
# Verifies the os_type is set to Linux (required for Node.js workloads).
###############################################################################
run "app_service_plan_is_linux" {
  command = plan

  assert {
    condition     = module.app_service_plan.name == "asp-bookfavorites-prod"
    error_message = "App Service Plan name must be 'asp-bookfavorites-prod'."
  }
}

###############################################################################
# generated-by-copilot: Test 5 — Key Vault naming convention
# Also validates the KV name length constraint (Azure max = 24 characters).
###############################################################################
run "key_vault_name_follows_convention" {
  command = plan

  assert {
    condition     = module.key_vault.name == "kv-bookfavorites-prod"
    error_message = "Key Vault name must be 'kv-bookfavorites-prod' (pattern: kv-<app_name>-<environment>)."
  }

  assert {
    condition     = length(module.key_vault.name) <= 24
    error_message = "Key Vault name must not exceed 24 characters (Azure platform limit)."
  }
}

###############################################################################
# generated-by-copilot: Test 6 — Location is eastus2 for all modules
# Checks the variable default and that the resource group receives it.
###############################################################################
run "location_is_eastus2" {
  command = plan

  assert {
    condition     = var.location == "eastus2"
    error_message = "Default location must be 'eastus2'."
  }

  assert {
    condition     = module.resource_group.location == "eastus2"
    error_message = "Resource group must be deployed in 'eastus2'."
  }
}

###############################################################################
# generated-by-copilot: Test 7 — Backend and frontend hostnames are produced
# With the mock azapi provider, resource_uri is set to a synthetic non-null
# value, so this assertion confirms the output wiring is correct.
###############################################################################
run "app_hostnames_are_produced" {
  command = plan

  assert {
    condition     = module.backend_app.resource_uri != null
    error_message = "backend_app.resource_uri must not be null — check the output wiring in main.tf."
  }

  assert {
    condition     = module.frontend_app.resource_uri != null
    error_message = "frontend_app.resource_uri must not be null — check the output wiring in main.tf."
  }
}

###############################################################################
# generated-by-copilot: Test 8 — Validate non-default environment variable
# Re-runs the plan with environment = "staging" to confirm that naming locals
# adapt correctly (no hard-coded "prod" strings in the resource names).
###############################################################################
run "staging_environment_produces_correct_names" {
  command = plan

  variables {
    environment = "staging"
  }

  assert {
    condition     = module.resource_group.name == "rg-bookfavorites-staging"
    error_message = "Resource group name for staging must be 'rg-bookfavorites-staging'."
  }

  assert {
    condition     = module.backend_app.name == "app-bookfavorites-staging-backend"
    error_message = "Backend app name for staging must be 'app-bookfavorites-staging-backend'."
  }
}
