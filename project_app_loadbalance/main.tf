resource "azurerm_resource_group" "res_group" {
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_network_security_group" "network_sec_group" {
  name                = var.security_group_name
  location            = azurerm_resource_group.res_group.location
  resource_group_name = azurerm_resource_group.res_group.name
}

resource "azurerm_virtual_network" "vitural_net" {
  name                = var.vnet_name
  location            = azurerm_resource_group.res_group.location
  resource_group_name = azurerm_resource_group.res_group.name
  address_space       = ["10.0.0.0/16"]
#   dns_servers         = ["10.0.0.4", "10.0.0.5"]
 

  tags = {
    environment = "Production"
  }
}
resource "azurerm_subnet" "subnet1" {
  name                 = var.subnet_name
  resource_group_name  = azurerm_resource_group.res_group.name
  virtual_network_name = azurerm_virtual_network.vitural_net.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_network_security_rule" "http" {
  name                        = "http"
  priority                    = 120
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range = "*"
  destination_port_range = "80"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.res_group.name
  network_security_group_name = azurerm_network_security_group.network_sec_group.name
}

resource "azurerm_network_security_rule" "https" {
  name                        = "https"
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range = "*"
  destination_port_range = "443"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.res_group.name
  network_security_group_name = azurerm_network_security_group.network_sec_group.name
}

resource "azurerm_network_security_rule" "ssh" {
  name                        = "ssh"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range = "*"
  destination_port_range = "22"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.res_group.name
  network_security_group_name = azurerm_network_security_group.network_sec_group.name
}
# create the subnet association if not creating the right ssec-group
resource "azurerm_subnet_network_security_group_association" "subnet_association" {
  subnet_id                 = azurerm_subnet.subnet1.id
  network_security_group_id = azurerm_network_security_group.network_sec_group.id
}



resource "azurerm_linux_virtual_machine_scale_set" "vir_machine_scale_set" {
  name                = var.virtual_scale_set_name
  resource_group_name = azurerm_resource_group.res_group.name
  location            = azurerm_resource_group.res_group.location
  sku                 = "Standard_B1ms"
  instances           = 2
  admin_username      = "adminuser"
   admin_ssh_key {
    username   = "adminuser"
    public_key = file("~/.ssh/use_on_cloud.pub")
  }


  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  os_disk {
    storage_account_type = "Standard_LRS"
    caching              = "ReadWrite"
  }

  network_interface {
    name    = "network_interface"
    primary = true

    ip_configuration {
      name                                   = "internal"
      primary                                = true
      subnet_id                              = azurerm_subnet.subnet1.id
      load_balancer_backend_address_pool_ids = [azurerm_lb_backend_address_pool.bepool.id]
    }
  }


  custom_data = base64encode(<<-EOF
  #!/bin/bash
  apt-get update -y
  apt-get install nginx -y
  systemctl enable nginx
  systemctl start nginx

  # Optional: create a custom index page
  echo "<h1>Hello from VMSS Instance $(hostname)</h1>" > /var/www/html/index.html
EOF
)

}
