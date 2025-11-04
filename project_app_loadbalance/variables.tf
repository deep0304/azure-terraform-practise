variable "resource_group_name" {
    type = string
    description = "Add the value for the resource group"
    default ="my-new-rg"
}
variable "location" {
    description = "location for the resource group"
    type = string
    default = "Central India"
}

variable "security_group_name" {
    description = "security group name"
    type = string
    default = "network-sec-group"
}
variable "vnet_name" {
    type = string
    default = "vnet"
}

variable "subnet_name" {
    type = string
    default = "subnet_name"
}
variable "virtual_scale_set_name"{
    type = string
    default = "virtual-s-set"
}
variable "subscription_id"{
    type = string
    description ="Subscription id"
}
variable "public_ip_name"{
    type = string
    default = "public_ip_for_lb"
}
variable "loadbalancer_name"{
    type = string
    default = "loadbalancer"
}
variable "backend_pool_name"{
    type = string
    default = "backendPool"
}
