terraform {
  required_version = ">= 1.5"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
  # [next] backend "azurerm" → state in the permanent foundation's storage account.
  # For now: local state (scaffold). The cluster is ephemeral; its state is recreated each session.
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}
