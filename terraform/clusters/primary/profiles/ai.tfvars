# ai — AI day (S12): platform pool + a larger Spot workload pool for LiteLLM/Qdrant/model serving.
cluster_name        = "aks-lab-primary"
resource_group_name = "rg-aks-lab-primary"
location            = "francecentral"

platform_vm_size    = "Standard_D2as_v5"
platform_node_count = 2

enable_workload_pool = true
workload_vm_size     = "Standard_D4as_v5"
workload_min_count   = 0
workload_max_count   = 4

enable_fallback_pool = true
os_disk_size_gb      = 48
