# Consumed by the ephemeral clusters via data.terraform_remote_state.foundation
output "resource_group_name" {
  value = azurerm_resource_group.foundation.name
}

output "location" {
  value = azurerm_resource_group.foundation.location
}

output "nodes_subnet_id" {
  value = azurerm_subnet.nodes.id
}

output "acr_id" {
  value = azurerm_container_registry.acr.id
}

output "acr_login_server" {
  value = azurerm_container_registry.acr.login_server
}

output "key_vault_id" {
  value = azurerm_key_vault.kv.id
}

output "dns_zone_id" {
  value = azurerm_dns_zone.lab.id
}

output "dns_zone_name" {
  value = azurerm_dns_zone.lab.name
}

output "dns_zone_resource_group" {
  value = azurerm_resource_group.foundation.name
}

output "admin_group_object_id" {
  value = azuread_group.lab_admins.object_id
}

output "tenant_id" {
  value = data.azurerm_client_config.current.tenant_id
}

output "github_oidc_client_id" {
  description = "Set as the AZURE_CLIENT_ID GitHub repo variable for azure/login@v2."
  value       = azuread_application.github.client_id
}
