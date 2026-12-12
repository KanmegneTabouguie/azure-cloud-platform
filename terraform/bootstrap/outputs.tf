output "resource_group_name" {
  value = azurerm_resource_group.state.name
}

output "storage_account_name" {
  value = azurerm_storage_account.state.name
}

output "tfstate_container" {
  value = azurerm_storage_container.tfstate.name
}

output "data_container" {
  value = azurerm_storage_container.data.name
}

output "backend_config_hint" {
  description = "Init foundation/clusters with: terraform init -backend-config=... using these."
  value       = "resource_group_name=${azurerm_resource_group.state.name} storage_account_name=${azurerm_storage_account.state.name} container_name=${azurerm_storage_container.tfstate.name} use_azuread_auth=true"
}
