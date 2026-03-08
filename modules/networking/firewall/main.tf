
resource "azurerm_public_ip" "this" {
  name                = "${var.name}-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_firewall" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = "AZFW_VNet"
  sku_tier            = var.sku_tier
  tags                = var.tags

  ip_configuration {
    name                 = "configuration"
    subnet_id            = var.azure_firewall_subnet_id
    public_ip_address_id = azurerm_public_ip.this.id
  }
}

