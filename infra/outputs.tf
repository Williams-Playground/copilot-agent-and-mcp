# generated-by-copilot: Root-module outputs surfaced after a successful apply.
# Use these values to configure DNS, CI/CD deployment targets, or monitoring dashboards.

output "resource_group_name" {
  description = "Name of the Azure Resource Group that contains all platform resources."
  value       = module.resource_group.name
}

output "backend_hostname" {
  description = <<-DESC
    Default hostname of the backend App Service (Node.js/Express).
    Within the VNet this resolves via the private endpoint DNS record.
    Example: app-bookfavorites-prod-backend.azurewebsites.net
  DESC
  value       = module.backend_app.resource_uri
}

output "frontend_hostname" {
  description = <<-DESC
    Default hostname of the frontend App Service (React/Vite SPA).
    Within the VNet this resolves via the private endpoint DNS record.
    Example: app-bookfavorites-prod-frontend.azurewebsites.net
  DESC
  value       = module.frontend_app.resource_uri
}

output "key_vault_id" {
  description = "Azure Resource ID of the Key Vault that stores platform secrets."
  value       = module.key_vault.resource_id
}

output "vnet_id" {
  description = "Azure Resource ID of the Virtual Network used for private networking."
  value       = module.vnet.resource_id
}
