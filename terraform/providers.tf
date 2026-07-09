# generated-by-copilot: Provider and backend configuration for Azure deployment
terraform {
  required_version = ">= 1.9, < 2.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "4.80.0"
    }
    azapi = {
      source  = "Azure/azapi"
      version = "2.10.0"
    }
  }

  # generated-by-copilot: Backend values are supplied at init time via -backend-config flags
  # or environment variables (ARM_RESOURCE_GROUP_NAME, ARM_STORAGE_ACCOUNT_NAME, etc.)
  backend "azurerm" {}
}

provider "azurerm" {
  features {}
}

provider "azapi" {}
