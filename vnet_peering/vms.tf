resource "azurerm_network_security_group" "network_sec_group" {
  name                = "network-sec-group"
  location            = azurerm_resource_group.resource_group_1.location
  resource_group_name = azurerm_resource_group.resource_group_1.name
}

resource "azurerm_network_security_rule" "ssh1" {
  name                        = "ssh-1"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range = "*"
  destination_port_range = "22"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.resource_group_1.name
  network_security_group_name = azurerm_network_security_group.network_sec_group.name
}
resource "azurerm_network_security_rule" "http1" {
  name                        = "http-1"
  priority                    = 200
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "80"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.resource_group_1.name
  network_security_group_name = azurerm_network_security_group.network_sec_group.name
}
resource "azurerm_network_security_rule" "allow_icmp1" {
  name                        = "Allow-ICMP1"
  priority                    = 300
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Icmp"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.resource_group_1.name
  network_security_group_name = azurerm_network_security_group.network_sec_group.name
}

resource "azurerm_public_ip" "public_ip_1" {
  name                = "public-ip-for-vm1"
  resource_group_name = azurerm_resource_group.resource_group_1.name
  location            = azurerm_resource_group.resource_group_1.location
  allocation_method   = "Static"

  tags = {
    environment = "test"
  }
}

resource "azurerm_network_interface" "nic1" {
  name                = "nic1"
  location            = azurerm_resource_group.resource_group_1.location
  resource_group_name = azurerm_resource_group.resource_group_1.name
  
  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet1.id
    private_ip_address_allocation = "Dynamic"
     public_ip_address_id          = azurerm_public_ip.public_ip_1.id
  }
}
resource "azurerm_network_interface_security_group_association" "nic1_association" {
  network_interface_id      = azurerm_network_interface.nic1.id
  network_security_group_id = azurerm_network_security_group.network_sec_group.id
}

# create the subnet association if not creating the right ssec-group
# resource "azurerm_subnet_network_security_group_association" "subnet_association" {
#   subnet_id                 = azurerm_subnet.subnet1.id
#   network_security_group_id = azurerm_network_security_group.network_sec_group.id
# }

resource "azurerm_linux_virtual_machine" "vmachine1" {
  name                = "vm1"
  resource_group_name = azurerm_resource_group.resource_group_1.name
  location            = azurerm_resource_group.resource_group_1.location
  size                = "Standard_F2"
  admin_username      = "adminuser"

  network_interface_ids = [
    azurerm_network_interface.nic1.id,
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
  echo "<h1>hello from vm1 $(hostname)</h1>" > /var/www/html/index.html
EOF
)
}