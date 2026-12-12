variable "subscription_id" {
  type        = string
  description = "Azure subscription GUID (terraform.tfvars, gitignored)."
}

variable "location" {
  type    = string
  default = "francecentral"
}

variable "resource_group_name" {
  type    = string
  default = "rg-platform-foundation"
}

variable "github_repo" {
  type        = string
  default     = "KanmegneTabouguie/azure-cloud-platform"
  description = "owner/repo — the OIDC federation subject binds to this (main + PRs)."
}

variable "admin_group_name" {
  type    = string
  default = "lab-admins"
}

variable "acr_name" {
  type        = string
  description = "Globally-unique ACR name (5-50 alnum)."
}

variable "key_vault_name" {
  type        = string
  description = "Globally-unique Key Vault name (3-24 alnum, start with a letter)."
}

variable "dns_zone_name" {
  type        = string
  default     = "azlab.devandre.sbs"
  description = "A (sub)domain you control + delegate to this Azure DNS zone's name servers."
}

variable "vnet_cidr" {
  type    = string
  default = "10.10.0.0/16"
}

variable "nodes_subnet_cidr" {
  type    = string
  default = "10.10.0.0/20"
}

variable "infra_budget_amount" {
  type    = number
  default = 30
}

variable "token_budget_amount" {
  type    = number
  default = 20
}

variable "budget_start_date" {
  type        = string
  default     = "2026-12-01T00:00:00Z"
  description = "Must be the first day of a month (RFC3339)."
}

variable "budget_contact_emails" {
  type    = list(string)
  default = ["kanmegnea@gmail.com"]
}

variable "token_resource_group_name" {
  type        = string
  default     = "rg-ai-tokens"
  description = "Isolates Azure OpenAI so the 20€ token budget is clean of infra (tagged separately)."
}
