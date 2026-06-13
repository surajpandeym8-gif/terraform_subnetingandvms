terraform {
  #   backend "azurerm" {
  #   resource_group_name  = "rgs1"                                    
  #   storage_account_name = "storagesuraj11"                              
  #   container_name       = "tfstate"                               
  #   key                  = "terraform.tfstate"                
  # }
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "=4.75.0"
    }
  }
}

# Configure the Microsoft Azure Provider
provider "azurerm" {
  features {}
}

