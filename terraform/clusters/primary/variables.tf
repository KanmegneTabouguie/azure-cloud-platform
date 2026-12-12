variable "subscription_id" {
  type        = string
  description = "Azure subscription GUID (terraform.tfvars, gitignored)."
}

variable "location" {
  type        = string
  description = "Azure region."
  default     = "francecentral"
}

variable "resource_group_name" {
  type        = string
  description = "RG for the EPHEMERAL cluster (destroyed each session — keep it separate from the foundation RG)."
  default     = "rg-aks-lab-primary"
}

variable "cluster_name" {
  type    = string
  default = "aks-lab-primary"
}

variable "kubernetes_version" {
  type        = string
  description = "Leave null to take the AKS default for the region."
  default     = null
}

# --- sizing (per profile tfvars) ---
variable "system_vm_size" {
  type        = string
  description = "System pool VM (B2s = cheapest viable; 8 GB nodes for obs-heavy profiles)."
  default     = "Standard_B2s"
}

variable "apps_vm_size" {
  type        = string
  description = "Spot app pool VM."
  default     = "Standard_D2as_v5"
}

variable "apps_min_count" {
  type    = number
  default = 0
}

variable "apps_max_count" {
  type    = number
  default = 3
}

variable "enable_apps_pool" {
  type        = bool
  description = "briques profile = false (system pool only); plateforme/ai = true."
  default     = true
}

variable "admin_group_object_ids" {
  type        = list(string)
  description = "Entra group object IDs granted cluster-admin via Azure RBAC (lab-admins)."
  default     = []
}

variable "ttl_hours" {
  type        = number
  description = "Informational tag — the session length; the box is destroyed well within it."
  default     = 8
}
