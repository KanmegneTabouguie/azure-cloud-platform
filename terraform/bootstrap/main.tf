resource "azurerm_resource_group" "state" {
  name     = var.resource_group_name
  location = var.location
  tags     = { project = "azure-cloud-platform", layer = "permanent", managed = "terraform" }
}

resource "azurerm_storage_account" "state" {
  name                     = var.storage_account_name
  resource_group_name      = azurerm_resource_group.state.name
  location                 = azurerm_resource_group.state.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  min_tls_version          = "TLS1_2"

  blob_properties {
    versioning_enabled = true
  }

  tags = azurerm_resource_group.state.tags
}

resource "azurerm_storage_container" "tfstate" {
  name                  = var.tfstate_container
  storage_account_name  = azurerm_storage_account.state.name
  container_access_type = "private"
}

resource "azurerm_storage_container" "data" {
  name                  = var.data_container
  storage_account_name  = azurerm_storage_account.state.name
  container_access_type = "private"
}
