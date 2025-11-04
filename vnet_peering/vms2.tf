resource "azurerm_network_security_group" "network_sec_group2" {
  name                = "network-sec-group2"
 location            = azurerm_resource_group.resource_group_2.location
  resource_group_name = azurerm_resource_group.resource_group_2.name
}

resource "azurerm_network_security_rule" "ssh2" {
  name                        = "ssh-2"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range = "*"
  destination_port_range = "22"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.resource_group_2.name
  network_security_group_name = azurerm_network_security_group.network_sec_group2.name
}
resource "azurerm_network_security_rule" "http2" {
  name                        = "http-2"
  priority                    = 200
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "80"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.resource_group_2.name
  network_security_group_name = azurerm_network_security_group.network_sec_group2.name
}
resource "azurerm_network_security_rule" "allow_icmp2" {
  name                        = "Allow-ICMP2"
  priority                    = 300
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Icmp"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.resource_group_2.name
  network_security_group_name = azurerm_network_security_group.network_sec_group2.name
}


resource "azurerm_public_ip" "public_ip_2" {
  name                = "public-ip-for-vm2"
  resource_group_name = azurerm_resource_group.resource_group_2.name
  location            = azurerm_resource_group.resource_group_2.location
  allocation_method   = "Static"

  tags = {
    environment = "test"
  }
}

resource "azurerm_network_interface" "nic2" {
  name                = "nic2"
  location            = azurerm_resource_group.resource_group_2.location
  resource_group_name = azurerm_resource_group.resource_group_2.name
  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet_2.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id = azurerm_public_ip.public_ip_2.id
  }
}
resource "azurerm_network_interface_security_group_association" "nic2_association" {
  network_interface_id      = azurerm_network_interface.nic2.id
  network_security_group_id = azurerm_network_security_group.network_sec_group2.id
}


# create the subnet association if not creating the right ssec-group
# resource "azurerm_subnet_network_security_group_association" "subnet_association2" {
#   subnet_id                 = azurerm_subnet.subnet_2.id
#   network_security_group_id = azurerm_network_security_group.network_sec_group2.id
# }
resource "azurerm_linux_virtual_machine" "vmachine2" {
  name                = "vm2"
 location            = azurerm_resource_group.resource_group_2.location
  resource_group_name = azurerm_resource_group.resource_group_2.name
  size                = "Standard_F2"
  admin_username      = "adminuser"
  network_interface_ids = [
    azurerm_network_interface.nic2.id,
  ]

  admin_ssh_key {
    username   = "adminuser"
    public_key = file("~/.ssh/use_on_cloud.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
  custom_data = base64encode(<<-EOF
  #!/bin/bash
  apt-get update -y
  apt-get install nginx -y
  systemctl enable nginx
  systemctl start nginx

  # Optional: create a custom index page
  echo "<h1>Hello from vm2 $(hostname)</h1>" > /var/www/html/index.html
EOF
)
}