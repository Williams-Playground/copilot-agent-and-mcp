# generated-by-copilot: Terraform core settings — provider versions and optional remote state backend.
# Pin ALL versions so every `terraform init` resolves to the same binaries.
terraform {
  required_version = ">= 1.9, < 2.0"

  required_providers {
    # generated-by-copilot: HashiCorp AzureRM provider — used for DNS zones, role assignments,
    # and Key Vault resources via the AVM Key Vault module.
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.80"
    }

    # generated-by-copilot: Azure/azapi provider — required transitively by the AVM web-site
    # and serverfarm modules, which use azapi_resource under the hood.
    azapi = {
      source  = "Azure/azapi"
      version = "~> 2.9"
    }
  }

  ###############################################################################
  # generated-by-copilot: Remote state backend — uncomment and fill in values  #
  # before running `terraform init` in a shared/CI environment.                 #
  # Create the storage account + container manually (or via a bootstrap script) #
  # BEFORE initialising: the backend cannot provision itself.                   #
  ###############################################################################
  # backend "azurerm" {
  #   resource_group_name  = "<REPLACE: rg holding the tfstate storage account>"
  #   storage_account_name = "<REPLACE: globally-unique storage account name>"
  #   container_name       = "tfstate"
  #   key                  = "bookfavorites/prod.tfstate"
  #   use_oidc             = true   # recommended: workload-identity federation for CI
  # }
}

# generated-by-copilot: AzureRM provider — features block required even when empty.
# Set subscription_id to scope deployments to a specific subscription, or omit to
# use the subscription discovered from the current az CLI / service-principal context.
provider "azurerm" {
  features {}
  # subscription_id = "<REPLACE: target subscription ID>"
}

# generated-by-copilot: AzAPI provider — configuration is picked up automatically
# from the same environment variables / MSI that AzureRM uses (ARM_CLIENT_ID, etc.).
provider "azapi" {}
