terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100"
    }
  }
}

# Se autentica con "az login" (cuenta Azure for Students).
provider "azurerm" {
  features {}
}
