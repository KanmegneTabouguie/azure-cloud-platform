data "azurerm_client_config" "current" {}

locals {
  infra_tags = { project = "azure-cloud-platform", layer = "permanent", managed = "terraform" }
  token_tags = { project = "azure-cloud-platform-tokens", layer = "permanent", managed = "terraform" }
}

# ---------------------------------------------------------------------------
# Permanent foundation RG + network (nodes subnet; pods are CNI-overlay, no subnet)
# ---------------------------------------------------------------------------
resource "azurerm_resource_group" "foundation" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.infra_tags
}

resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-lab"
  location            = azurerm_resource_group.foundation.location
  resource_group_name = azurerm_resource_group.foundation.name
  address_space       = [var.vnet_cidr]
  tags                = local.infra_tags
}

resource "azurerm_subnet" "nodes" {
  name                 = "snet-aks-nodes"
  resource_group_name  = azurerm_resource_group.foundation.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [var.nodes_subnet_cidr]
}

resource "azurerm_network_security_group" "nodes" {
  name                = "nsg-aks-nodes"
  location            = azurerm_resource_group.foundation.location
  resource_group_name = azurerm_resource_group.foundation.name
  tags                = local.infra_tags
}

resource "azurerm_subnet_network_security_group_association" "nodes" {
  subnet_id                 = azurerm_subnet.nodes.id
  network_security_group_id = azurerm_network_security_group.nodes.id
}

# ---------------------------------------------------------------------------
# ACR (Basic) — the main permanent cost (~5 €/mo)
# ---------------------------------------------------------------------------
resource "azurerm_container_registry" "acr" {
  name                = var.acr_name
  resource_group_name = azurerm_resource_group.foundation.name
  location            = azurerm_resource_group.foundation.location
  sku                 = "Basic"
  admin_enabled       = false
  tags                = local.infra_tags
}

# ---------------------------------------------------------------------------
# Key Vault (RBAC authorization — ESO/app/workloads read via Workload Identity)
# ---------------------------------------------------------------------------
resource "azurerm_key_vault" "kv" {
  name                       = var.key_vault_name
  resource_group_name        = azurerm_resource_group.foundation.name
  location                   = azurerm_resource_group.foundation.location
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true
  purge_protection_enabled   = false
  soft_delete_retention_days = 7
  tags                       = local.infra_tags
}

# ---------------------------------------------------------------------------
# Azure DNS zone (permanent; external-dns writes records each session to the
# ephemeral public IP — delegate this (sub)domain's NS to this zone).
# ---------------------------------------------------------------------------
resource "azurerm_dns_zone" "lab" {
  name                = var.dns_zone_name
  resource_group_name = azurerm_resource_group.foundation.name
  tags                = local.infra_tags
}

# ---------------------------------------------------------------------------
# Entra admin group → granted cluster-admin via Azure RBAC in modules/aks
# ---------------------------------------------------------------------------
resource "azuread_group" "lab_admins" {
  display_name     = var.admin_group_name
  security_enabled = true
}

# ---------------------------------------------------------------------------
# GitHub Actions OIDC federation — zero Azure secrets in CI
# ---------------------------------------------------------------------------
resource "azuread_application" "github" {
  display_name = "github-actions-azure-cloud-platform"
}

resource "azuread_service_principal" "github" {
  client_id = azuread_application.github.client_id
}

resource "azuread_application_federated_identity_credential" "main" {
  application_id = azuread_application.github.id
  display_name   = "github-main"
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_repo}:ref:refs/heads/main"
}

resource "azuread_application_federated_identity_credential" "pr" {
  application_id = azuread_application.github.id
  display_name   = "github-pr"
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_repo}:pull_request"
}

# CI needs to provision infra (Contributor) + create role assignments (User Access Administrator)
resource "azurerm_role_assignment" "github_contributor" {
  scope                = "/subscriptions/${var.subscription_id}"
  role_definition_name = "Contributor"
  principal_id         = azuread_service_principal.github.object_id
}

resource "azurerm_role_assignment" "github_uaa" {
  scope                = "/subscriptions/${var.subscription_id}"
  role_definition_name = "User Access Administrator"
  principal_id         = azuread_service_principal.github.object_id
}

# ---------------------------------------------------------------------------
# Token RG — isolates Azure OpenAI so its 20€ budget is separate from infra
# ---------------------------------------------------------------------------
resource "azurerm_resource_group" "tokens" {
  name     = var.token_resource_group_name
  location = var.location
  tags     = local.token_tags
}

# ---------------------------------------------------------------------------
# Budgets — alerts only WARN; destroy + check-orphans is the real guard.
# Infra budget is tag-scoped (project=azure-cloud-platform) so it excludes the
# token RG (tagged ...-tokens). 30€ thresholds at 20/25/30 => 66.67/83.33/100 %.
# ---------------------------------------------------------------------------
resource "azurerm_consumption_budget_subscription" "infra" {
  name            = "infra-budget"
  subscription_id = "/subscriptions/${var.subscription_id}"
  amount          = var.infra_budget_amount
  time_grain      = "Monthly"

  time_period {
    start_date = var.budget_start_date
  }

  filter {
    tag {
      name   = "project"
      values = ["azure-cloud-platform"]
    }
  }

  # Azure requires whole-number % thresholds → 67/83/100 of 30 € ≈ alerts at ~20/25/30 €.
  dynamic "notification" {
    for_each = { warn = 67, high = 83, cap = 100 }
    content {
      enabled        = true
      threshold      = notification.value
      operator       = "GreaterThanOrEqualTo"
      threshold_type = "Actual"
      contact_emails = var.budget_contact_emails
    }
  }
}

resource "azurerm_consumption_budget_resource_group" "tokens" {
  name              = "tokens-budget"
  resource_group_id = azurerm_resource_group.tokens.id
  amount            = var.token_budget_amount
  time_grain        = "Monthly"

  time_period {
    start_date = var.budget_start_date
  }

  dynamic "notification" {
    for_each = { warn = 50, high = 80, cap = 100 }
    content {
      enabled        = true
      threshold      = notification.value
      operator       = "GreaterThanOrEqualTo"
      threshold_type = "Actual"
      contact_emails = var.budget_contact_emails
    }
  }
}
