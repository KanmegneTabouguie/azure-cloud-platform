# plateforme — DEFAULT for workload days (S7-S11): platform pool + Spot workload pool 0->3 + fallback 0-1.
# subscription_id + foundation_state_storage_account go in terraform.tfvars (gitignored).
cluster_name        = "aks-lab-primary"
resource_group_name = "rg-aks-lab-primary"
location            = "francecentral"

platform_vm_size    = "Standard_D2as_v5"
platform_node_count = 2

enable_workload_pool = true
workload_vm_size     = "Standard_D2as_v5"
workload_min_count   = 0
workload_max_count   = 3

enable_fallback_pool = true
os_disk_size_gb      = 32
