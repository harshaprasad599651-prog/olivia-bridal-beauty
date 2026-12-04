terraform {
  required_version = ">= 1.6"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }

  # State lives in an Azure Storage account (it contains secrets, so never keep it in git).
  # Settings come from backend.hcl -- see backend.hcl.example and scripts/bootstrap-state.sh.
  backend "azurerm" {}
}

provider "azurerm" {
  features {}
  # Subscription comes from the ARM_SUBSCRIPTION_ID environment variable
  # (scripts/deploy.sh sets it from `az account show`).
}
