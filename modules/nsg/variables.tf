variable "nsg_name" {
  type        = string
  description = "Name of the NSG"
}

variable "location" {
  type        = string
  description = "Azure location"
}

variable "resource_group_name" {
  type        = string
  description = "Resource Group name"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID to associate NSG"
}
