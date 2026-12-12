# briques — platform/infra days (S3-S6): platform pool ONLY, no workload/fallback pools (cheapest).
cluster_name        = "aks-lab-primary"
resource_group_name = "rg-aks-lab-primary"
location            = "francecentral"

platform_vm_size    = "Standard_D2as_v5"
platform_node_count = 2

enable_workload_pool = false
enable_fallback_pool = false
os_disk_size_gb      = 32
