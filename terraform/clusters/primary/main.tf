# =============================================================================
# EPHEMERAL AKS cluster — applied at session start, destroyed at session end.
# Free tier · Azure CNI Overlay + Cilium · Workload Identity · Entra RBAC (local accounts OFF) ·
# B2s system pool · optional Spot app pool (autoscale 0-3). Budget guard = destroy, not stop.
# =============================================================================

locals {
  tags = {
    project = "azure-cloud-platform"
    profile = basename(trimsuffix(try(var.resource_group_name, "lab"), ""))
    owner   = "kanmegne"
    ttl     = "${var.ttl_hours}h"
    managed = "terraform"
    layer   = "ephemeral"
  }
}

resource "azurerm_resource_group" "primary" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.tags
}

resource "azurerm_kubernetes_cluster" "primary" {
  name                = var.cluster_name
  location            = azurerm_resource_group.primary.location
  resource_group_name = azurerm_resource_group.primary.name
  dns_prefix          = var.cluster_name
  kubernetes_version  = var.kubernetes_version

  sku_tier = "Free" # no SLA — fine under 10 nodes; Standard (paid) only for a one-off SLA lab

  default_node_pool {
    name                        = "system"
    vm_size                     = var.system_vm_size
    node_count                  = 1
    os_disk_size_gb             = 30 # shrink from the 128 GB default
    os_sku                      = "Ubuntu"
    temporary_name_for_rotation = "systmp"
  }

  identity {
    type = "SystemAssigned"
  }

  # Azure CNI Overlay with the Cilium dataplane (network policies; AKS default for new clusters).
  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    network_data_plane  = "cilium"
    load_balancer_sku   = "standard"
  }

  # Keyless pod identity + no shared cluster secret.
  oidc_issuer_enabled       = true
  workload_identity_enabled = true

  # Entra-integrated auth + Azure RBAC, local accounts disabled (PLAN: identity is the perimeter).
  local_account_disabled = true
  azure_active_directory_role_based_access_control {
    azure_rbac_enabled     = true
    admin_group_object_ids = var.admin_group_object_ids
  }

  tags = local.tags
}

# Spot app pool — autoscale 0-3. Budget is computed at NON-Spot price; Spot is a bonus.
resource "azurerm_kubernetes_cluster_node_pool" "apps" {
  count = var.enable_apps_pool ? 1 : 0

  name                  = "apps"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.primary.id
  vm_size               = var.apps_vm_size
  os_disk_size_gb       = 30

  priority        = "Spot"
  eviction_policy = "Delete"
  spot_max_price  = -1 # pay up to the on-demand price (never evicted on price)

  auto_scaling_enabled = true
  min_count            = var.apps_min_count
  max_count            = var.apps_max_count

  node_labels = { "kubernetes.azure.com/scalesetpriority" = "spot" }
  node_taints = ["kubernetes.azure.com/scalesetpriority=spot:NoSchedule"]

  tags = local.tags
}

output "cluster_name" {
  value = azurerm_kubernetes_cluster.primary.name
}

output "resource_group" {
  value = azurerm_resource_group.primary.name
}

output "get_credentials" {
  description = "Fetch kubeconfig (Entra-gated)."
  value       = "az aks get-credentials -g ${azurerm_resource_group.primary.name} -n ${azurerm_kubernetes_cluster.primary.name} --overwrite-existing"
}
