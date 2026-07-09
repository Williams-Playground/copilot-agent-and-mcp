# generated-by-copilot: Outputs for the deployed Azure infrastructure

output "resource_group_name" {
  description = "Name of the resource group."
  value       = module.resource_group.name
}

output "vnet_id" {
  description = "Resource ID of the virtual network."
  value       = module.vnet.resource_id
}

output "app_service_plan_id" {
  description = "Resource ID of the App Service Plan."
  value       = module.app_service_plan.resource_id
}

output "backend_app_name" {
  description = "Name of the backend App Service."
  value       = module.backend_app.name
}

output "backend_app_url" {
  description = "Default hostname of the backend App Service."
  value       = "https://${module.backend_app.resource_uri}"
}

output "frontend_app_name" {
  description = "Name of the frontend App Service."
  value       = module.frontend_app.name
}

output "frontend_app_url" {
  description = "Default hostname of the frontend App Service."
  value       = "https://${module.frontend_app.resource_uri}"
}

output "private_dns_zone_id" {
  description = "Resource ID of the App Service private DNS zone."
  value       = azurerm_private_dns_zone.app_service.id
}
