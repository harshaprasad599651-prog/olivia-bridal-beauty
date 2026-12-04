output "frontend_url" {
  description = "Public URL of the website."
  value       = "https://${azurerm_container_app.frontend.ingress[0].fqdn}"
}

output "backend_internal_fqdn" {
  description = "Internal address of the API (only reachable inside the Container Apps environment)."
  value       = azurerm_container_app.backend.ingress[0].fqdn
}

output "resource_group_name" {
  value = azurerm_resource_group.main.name
}

output "acr_name" {
  value = azurerm_container_registry.main.name
}

output "acr_login_server" {
  value = azurerm_container_registry.main.login_server
}
