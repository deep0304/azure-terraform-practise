output "public_ip_vm1" {
  value = azurerm_public_ip.public_ip_1.ip_address
}

output "public_ip_vm2" {
  value = azurerm_public_ip.public_ip_2.ip_address
}

 output "private_ip_vm1" {
  value = azurerm_network_interface.nic1.ip_configuration[0].private_ip_address
}

output "private_ip_vm2" {
  value = azurerm_network_interface.nic2.ip_configuration[0].private_ip_address
}