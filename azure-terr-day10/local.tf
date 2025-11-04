locals{
    nsg_rules = {
        "allow_http" = {
            priority = 100
            destination_port_range = 80
            description = "allow http requests"

        }
        "allow_https" = {
            priority = 110
            destination_port_range = 443
            description = "allow https"

        }
    }
}