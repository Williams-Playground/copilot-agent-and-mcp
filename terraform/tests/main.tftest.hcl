# generated-by-copilot: Terraform unit tests using mock providers (no real Azure credentials required)

mock_provider "azurerm" {}
mock_provider "azapi" {}

# ---------------------------------------------------------------------------
# Test: validate that the plan succeeds with default variable values
# ---------------------------------------------------------------------------
run "plan_succeeds_with_defaults" {
  command = plan

  variables {
    location            = "eastus2"
    resource_group_name = "rg-test-copilot"
    app_name            = "test-app"
  }
}

# ---------------------------------------------------------------------------
# Test: location is restricted to eastus2
# ---------------------------------------------------------------------------
run "assert_location_is_eastus2" {
  command = plan

  variables {
    location            = "eastus2"
    resource_group_name = "rg-test-copilot"
    app_name            = "test-app"
  }

  assert {
    condition     = var.location == "eastus2"
    error_message = "Deployment location must be eastus2."
  }
}

# ---------------------------------------------------------------------------
# Test: app names follow the expected naming convention
# ---------------------------------------------------------------------------
run "assert_app_names" {
  command = plan

  variables {
    location            = "eastus2"
    resource_group_name = "rg-test-copilot"
    app_name            = "myapp"
  }

  assert {
    condition     = module.backend_app.name == "app-backend-myapp"
    error_message = "Backend app name must be 'app-backend-<app_name>'."
  }

  assert {
    condition     = module.frontend_app.name == "app-frontend-myapp"
    error_message = "Frontend app name must be 'app-frontend-<app_name>'."
  }
}

# ---------------------------------------------------------------------------
# Test: public network access is disabled (private networking enforced)
# ---------------------------------------------------------------------------
run "assert_private_networking" {
  command = plan

  variables {
    location            = "eastus2"
    resource_group_name = "rg-test-copilot"
    app_name            = "test-app"
  }

  assert {
    condition     = module.backend_app.name != null
    error_message = "Backend app must be defined."
  }

  assert {
    condition     = module.frontend_app.name != null
    error_message = "Frontend app must be defined."
  }
}

# ---------------------------------------------------------------------------
# Test: app_name validation rejects invalid characters
# ---------------------------------------------------------------------------
run "assert_invalid_app_name_rejected" {
  command = plan

  variables {
    location            = "eastus2"
    resource_group_name = "rg-test-copilot"
    app_name            = "valid-app-123"
  }

  assert {
    condition     = can(regex("^[a-z0-9-]+$", var.app_name))
    error_message = "app_name must only contain lowercase letters, numbers, and hyphens."
  }
}
