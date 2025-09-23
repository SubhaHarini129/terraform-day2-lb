output "public_ip" {
  description = "Public IP of the VM"
  value       = azurerm_public_ip.vm_pip.ip_address
}

output "nic_id" {
  description = "NIC ID of the VM"
  value       = azurerm_network_interface.vm_nic.id
}
