terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
  # LOCAL state on purpose — this dir CREATES the remote-state backend the others use.
  # Run once, by hand. Commit nothing secret; the SA name is not a secret.
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}
