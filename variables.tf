# Resource Group
variable "rg_name" {
  description = "Name of the Azure Resource Group"
  type        = string
  default     = "tf-day2-rg"
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "East US"
}

# VM Configuration
variable "vm_admin_username" {
  description = "Admin username for VMs"
  type        = string
  default     = "azureuser"
}

variable "vm_admin_password" {
  description = "Admin password for VMs"
  type        = string
  default     = "Password1234!"
}

# List of VMs to create dynamically
variable "vms" {
  description = "List of VMs to deploy"
  type = list(object({
    name = string
    size = string
  }))
  default = [
    { name = "webvm1", size = "Standard_B1s" },
    { name = "webvm2", size = "Standard_B2s" }
  ]
}

# Optional: Tags for resources
variable "tags" {
  description = "Tags to apply to Azure resources"
  type        = map(string)
  default = {
    Environment = "Dev"
    Project     = "TerraformLearning"
    Owner       = "Subha"
  }
}
