resource "azurerm_public_ip" "vm_pip" {
  name                = "${var.vm_name}-pip"
  location            = var.location
  resource_group_name = var.rg_name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "vm_nic" {
  name                = "${var.vm_name}-nic"
  location            = var.location
  resource_group_name = var.rg_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm_pip.id
  }
}

resource "azurerm_linux_virtual_machine" "vm" {
  name                = var.vm_name
  location            = var.location
  resource_group_name = var.rg_name
  size                = var.vm_size
  admin_username      = var.admin_username
  admin_password      = var.admin_password
  disable_password_authentication = false

  network_interface_ids = [
    azurerm_network_interface.vm_nic.id
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-focal"
    sku       = "20_04-lts"
    version   = "latest"
}

  custom_data = base64encode(<<-EOF
              #!/bin/bash
              apt-get update -y
              apt-get install -y nginx
              systemctl enable nginx
              echo "<h1>Welcome from Terraform VM</h1>" > /var/www/html/index.html
              systemctl restart nginx
              EOF
  )
}

variable "backend_pool_id" {
  description = "LB backend pool id"
  type        = string
  default     = "null"
}

# Associate NIC to LB backend pool if provided
# resource "azurerm_network_interface_backend_address_pool_association" "nic_lb_assoc" {
#   for_each = var.backend_pool_id != null && var.backend_pool_id != "" ? toset([var.backend_pool_id]) : []

#   network_interface_id    = azurerm_network_interface.vm_nic.id
#   ip_configuration_name   = "internal"
#   backend_address_pool_id = each.value
# }

# resource "azurerm_network_interface_backend_address_pool_association" "nic_lb_assoc" {
#   network_interface_id    = azurerm_network_interface.vm_nic.id
#   ip_configuration_name   = "internal"
#   backend_address_pool_id = azurerm_lb_backend_address_pool.backend_pool.id
# }

# resource "azurerm_network_interface_backend_address_pool_association" "nic_lb_assoc" {
#   for_each = toset(var.backend_pool_ids)

#   network_interface_id    = azurerm_network_interface.vm_nic.id
#   ip_configuration_name   = "internal"
#   backend_address_pool_id = each.value
# }
# resource "azurerm_network_interface_backend_address_pool_association" "nic_lb_assoc" {
#   for_each = toset(var.backend_pool_ids)

#   network_interface_id    = azurerm_network_interface.vm_nic.id
#   ip_configuration_name   = "internal"
#   backend_address_pool_id = each.value
# }
resource "azurerm_network_interface_backend_address_pool_association" "nic_lb_assoc" {
  for_each = var.backend_pool_ids

  network_interface_id    = azurerm_network_interface.vm_nic.id
  ip_configuration_name   = "internal"
  backend_address_pool_id = each.value
}
