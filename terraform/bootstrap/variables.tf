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
  default = "rg-platform-state"
}

variable "storage_account_name" {
  type        = string
  description = "Globally-unique SA name (3-24 lowercase alnum) for tfstate + cluster-data dumps."
}

variable "tfstate_container" {
  type    = string
  default = "tfstate"
}

variable "data_container" {
  type        = string
  default     = "cluster-data"
  description = "Holds the seed/restore data dumps (separate from tfstate — ADR-0003 teardown order)."
}
