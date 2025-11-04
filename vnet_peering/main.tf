resource "azurerm_resource_group" "resource_group_1"{
    name = "resource-grp-one"
    location = "eastasia"
}

resource "azurerm_virtual_network" "vnet_1"{
    name = "virtual-network-one"
    resource_group_name = azurerm_resource_group.resource_group_1.name
    location = azurerm_resource_group.resource_group_1.location
    address_space = ["10.0.0.0/16"]
}
resource "azurerm_subnet" "subnet1" {
    name = "vnet-one-subnet"
  resource_group_name = azurerm_resource_group.resource_group_1.name
  virtual_network_name = azurerm_virtual_network.vnet_1.name
  address_prefixes = ["10.0.0.0/24"]

}

resource "azurerm_resource_group" "resource_group_2"{
    name = "resource-group-two"
    location = "centralindia"
}
resource "azurerm_virtual_network" "vnet2"{
    name = "virtual-network-two"
  resource_group_name =  azurerm_resource_group.resource_group_2.name
    location = azurerm_resource_group.resource_group_2.location
  address_space = ["10.1.0.0/16"]

}
resource "azurerm_subnet" "subnet_2"{
    name = "vnet-two-subnet"
  virtual_network_name = azurerm_virtual_network.vnet2.name
  address_prefixes = ["10.1.0.0/24"]
  resource_group_name = azurerm_resource_group.resource_group_2.name

}

#peering
resource "azurerm_virtual_network_peering" "peer_1_2" {
  name                      = "vnetpeer1to2"
  resource_group_name       = azurerm_resource_group.resource_group_1.name
  virtual_network_name      = azurerm_virtual_network.vnet_1.name
  remote_virtual_network_id = azurerm_virtual_network.vnet2.id
}

resource "azurerm_virtual_network_peering" "peer_2_1" {
  name                      = "vnetpeer2to1"
  resource_group_name       = azurerm_resource_group.resource_group_2.name
  virtual_network_name      = azurerm_virtual_network.vnet2.name
  remote_virtual_network_id = azurerm_virtual_network.vnet_1.id
}