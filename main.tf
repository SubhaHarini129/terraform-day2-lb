terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  required_version = ">= 1.3.0"

#   backend "azurerm" {
#     resource_group_name  = "learn-terraform-rg"
#     storage_account_name = "harinilearnterraform123"
#     container_name       = "tfstate"
#     key                  = "terraform.tfstate"
#   }
}

provider "azurerm" {
  features {}
  subscription_id = "320fb61f-2500-4465-9cb2-ca21d99aa5b2"
}
# Resource Group
resource "azurerm_resource_group" "rg" {
  name     = var.rg_name
  location = var.location
  tags     = var.tags
}

# Call VNet module
module "network" {
  source             = "./modules/network"
  rg_name            = azurerm_resource_group.rg.name
  location           = var.location
  vnet_name          = "myVNet"
  vnet_address_space = ["10.0.0.0/16"]
  subnet_name        = "mySubnet"
  subnet_prefix      = "10.0.1.0/24"
}

# module "web_vm" {
#   source         = "./modules/vm"
#   rg_name        = azurerm_resource_group.rg.name
#   location       = azurerm_resource_group.rg.location
#   subnet_id      = module.network.subnet_id
#   vm_name        = "webserver1"
#   vm_size        = "Standard_B1s"
#   admin_username = var.vm_admin_username
#   admin_password = var.vm_admin_password
# }


module "web_nsg" {
  source              = "./modules/nsg"
  nsg_name            = "web-nsg"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  subnet_id           = module.network.subnet_id
}
# Load Balancer
module "web_lb" {
  source              = "./modules/lb"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  lb_name             = "web-lb"
}

# VM1
module "web_vm1" {
  source              = "./modules/vm"
  location            = azurerm_resource_group.rg.location
  rg_name = azurerm_resource_group.rg.name
  subnet_id           = module.network.subnet_id
  vm_name             = "web-vm1"
  vm_size        = "Standard_B1s"
  admin_username      = "azureuser"
  admin_password = "/Users/subhaharini/.ssh/id_rsa.pub"
  backend_pool_ids = {
  "lbpool1" = module.web_lb.lb_backend_pool_id
}

}

# VM2
module "web_vm2" {
  source              = "./modules/vm"
  location            = azurerm_resource_group.rg.location
  rg_name = azurerm_resource_group.rg.name
  subnet_id           = module.network.subnet_id
  vm_name             = "web-vm2"
  vm_size        = "Standard_B1s"
  admin_username      = "azureuser"
  admin_password = "/Users/subhaharini/.ssh/id_rsa.pub"
  backend_pool_ids = {
  "lbpool1" = module.web_lb.lb_backend_pool_id
}

}
