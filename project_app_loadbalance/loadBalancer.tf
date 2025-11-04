resource "azurerm_public_ip" "public_ip" {
  name                = var.public_ip_name
  location            = azurerm_resource_group.res_group.location
  resource_group_name = azurerm_resource_group.res_group.name
  allocation_method   = "Static"
  sku = "Standard"
# explain why we are doing this part

}

resource "azurerm_lb" "load_balancer" {
  name                = var.loadbalancer_name
  location            = azurerm_resource_group.res_group.location
  resource_group_name = azurerm_resource_group.res_group.name
  sku ="Standard" 
  

  frontend_ip_configuration {
    name                 = "PublicIPAddress"
    public_ip_address_id = azurerm_public_ip.public_ip.id

  }
}


resource "azurerm_lb_backend_address_pool" "bepool" {
  name            = var.backend_pool_name
  loadbalancer_id = azurerm_lb.load_balancer.id

}
resource "azurerm_lb_probe" "lb_prob" {
  loadbalancer_id = azurerm_lb.load_balancer.id
  name            = "http"
  port            = 80
  protocol = "Http"
  request_path = "/"
}
resource "azurerm_lb_rule" "load_bal_rule" {
  name                           = "http"
  loadbalancer_id                = azurerm_lb.load_balancer.id
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 80
  frontend_ip_configuration_name = "PublicIPAddress"
  backend_address_pool_ids = [azurerm_lb_backend_address_pool.bepool.id]
  probe_id = azurerm_lb_probe.lb_prob.id
}


