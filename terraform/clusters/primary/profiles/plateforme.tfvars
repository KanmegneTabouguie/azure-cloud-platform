# plateforme profile — B2s system + Spot app pool (Argo CD, observability, enterprise/startup workloads).
# ~1.3 €/session with Spot. Copy to briques.tfvars (enable_apps_pool=false) / ai.tfvars (bigger apps VM).
# subscription_id is read from terraform.tfvars (gitignored) — not here.
resource_group_name = "rg-aks-lab-primary"
cluster_name        = "aks-lab-primary"
location            = "francecentral"

system_vm_size   = "Standard_B2s"
enable_apps_pool = true
apps_vm_size     = "Standard_D2as_v5"
apps_min_count   = 0
apps_max_count   = 3

# admin_group_object_ids = ["<lab-admins Entra group object id>"]
