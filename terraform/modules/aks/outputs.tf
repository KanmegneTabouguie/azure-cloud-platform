output "cluster_name" {
  value = azurerm_kubernetes_cluster.this.name
}

output "resource_group" {
  value = azurerm_resource_group.cluster.name
}

output "oidc_issuer_url" {
  value = azurerm_kubernetes_cluster.this.oidc_issuer_url
}

output "get_credentials" {
  description = "Fetch kubeconfig (Entra-gated)."
  value       = "az aks get-credentials -g ${azurerm_resource_group.cluster.name} -n ${azurerm_kubernetes_cluster.this.name} --overwrite-existing"
}

output "workload_identity_client_ids" {
  description = "Annotate each ServiceAccount: azure.workload.identity/client-id = <this>."
  value       = { for k, u in azurerm_user_assigned_identity.wi : k => u.client_id }
}
