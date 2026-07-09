# generated-by-copilot: Input variables for the Azure App Service deployment
variable "location" {
  type        = string
  description = "Azure region for all resources. Must be eastus2."
  default     = "eastus2"

  validation {
    condition     = var.location == "eastus2"
    error_message = "Location must be eastus2."
  }
}

variable "resource_group_name" {
  type        = string
  description = "Name of the resource group to create."
  default     = "rg-copilot-app"
}

variable "app_name" {
  type        = string
  description = "Base name used to derive all resource names. Must be lowercase alphanumeric with hyphens."

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.app_name))
    error_message = "app_name must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "sku_name" {
  type        = string
  description = "SKU for the App Service Plan. P1v3 or higher is required for VNet integration."
  default     = "P1v3"
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to all resources."
  default     = {}
}
