terraform {
  required_version = ">= 1.17.0, < 1.18.0"
  backend "azurerm" {
    use_azuread_auth = true
    use_oidc         = true
  }
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 5.15.0"
    }
  }
}

provider "azurerm" {
  subscription_id = trimspace(var.ARM_SUBSCRIPTION_ID)
  tenant_id       = var.ARM_TENANT_ID
  client_id       = var.ARM_CLIENT_ID
  features {}
}