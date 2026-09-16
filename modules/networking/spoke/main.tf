
resource "azurerm_resource_group" "this" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# DDoS Protection Plan (optional)
resource "azurerm_ddos_protection_plan" "ddos" {
  count               = var.enable_ddos_protection ? 1 : 0
  name                = "${var.vnet_name}-ddos-plan"
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name
  tags                = var.tags
}

# Virtual Network with enhanced security
resource "azurerm_virtual_network" "this" {
  name                = var.vnet_name
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  address_space       = var.address_space
  tags                = var.tags
  
  # DNS configuration
  dns_servers = length(var.dns_servers) > 0 ? var.dns_servers : null
  
  # DDoS Protection
  ddos_protection_plan_id = var.enable_ddos_protection && var.ddos_protection_plan_id == null ? azurerm_ddos_protection_plan.ddos[0].id : var.ddos_protection_plan_id
}

# Route Table (UDR)
resource "azurerm_route_table" "spoke_routes" {
  count               = var.enable_udr && length(var.udr_routes) > 0 ? 1 : 0
  name                = "${var.vnet_name}-route-table"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  tags                = var.tags
  
  disable_bgp_route_propagation = false
  
  dynamic "route" {
    for_each = var.udr_routes
    content {
      name                   = route.key
      address_prefix         = route.value.address_prefix
      next_hop_type          = route.value.next_hop_type
      next_hop_in_ip_address = route.value.next_hop_type == "VirtualAppliance" ? route.value.next_hop_ip_address : null
    }
  }
}

# Network Security Group
resource "azurerm_network_security_group" "spoke_nsg" {
  count               = var.enable_nsg ? 1 : 0
  name                = "${var.vnet_name}-nsg"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  tags                = var.tags
  
  dynamic "security_rule" {
    for_each = var.nsg_rules
    content {
      name                           = security_rule.key
      priority                       = security_rule.value.priority
      direction                      = security_rule.value.direction
      access                         = security_rule.value.access
      protocol                       = security_rule.value.protocol
      source_port_range             = length(security_rule.value.source_port_ranges) > 0 ? null : security_rule.value.source_port_range
      destination_port_range        = length(security_rule.value.destination_port_ranges) > 0 ? null : security_rule.value.destination_port_range
      source_address_prefix         = length(security_rule.value.source_address_prefixes) > 0 ? null : security_rule.value.source_address_prefix
      destination_address_prefix    = length(security_rule.value.destination_address_prefixes) > 0 ? null : security_rule.value.destination_address_prefix
      source_port_ranges            = length(security_rule.value.source_port_ranges) > 0 ? security_rule.value.source_port_ranges : null
      destination_port_ranges       = length(security_rule.value.destination_port_ranges) > 0 ? security_rule.value.destination_port_ranges : null
      source_address_prefixes       = length(security_rule.value.source_address_prefixes) > 0 ? security_rule.value.source_address_prefixes : null
      destination_address_prefixes  = length(security_rule.value.destination_address_prefixes) > 0 ? security_rule.value.destination_address_prefixes : null
      description                   = security_rule.value.description
    }
  }
}

# Subnets with NSG and UDR associations
resource "azurerm_subnet" "subnets" {
  for_each = var.subnets
  
  name                 = each.key
  resource_group_name  = azurerm_resource_group.this.name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = each.value.address_prefixes
  
  # Service Endpoints
  service_endpoints = each.value.service_endpoints
  
  # Private Endpoint/Link policies
  private_endpoint_network_policies_enabled    = each.value.private_endpoint_network_policies_enabled
  private_link_service_network_policies_enabled = each.value.private_link_service_network_policies_enabled
  
  # NSG Association
  network_security_group_id = var.enable_nsg ? azurerm_network_security_group.spoke_nsg[0].id : null
  
  # Route Table Association
  route_table_id = var.enable_udr && length(var.udr_routes) > 0 ? azurerm_route_table.spoke_routes[0].id : null
  
  # Delegations
  dynamic "delegation" {
    for_each = each.value.delegation != null ? each.value.delegation : []
    content {
      name = delegation.value.name
      
      service_delegation {
        name    = delegation.value.service_delegation.name
        actions = delegation.value.service_delegation.actions
      }
    }
  }
}

# VNet Peering with Hub
resource "azurerm_virtual_network_peering" "spoke_to_hub" {
  count = var.enable_vnet_peering_with_hub ? 1 : 0
  
  name                         = "${var.vnet_name}-to-hub"
  resource_group_name          = azurerm_resource_group.this.name
  virtual_network_name         = azurerm_virtual_network.this.name
  remote_virtual_network_id    = var.hub_vnet_id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = var.enable_gateway_transit
  use_remote_gateways          = var.use_remote_gateways
}

# Resource lock to prevent accidental deletion
resource "azurerm_management_lock" "vnet_lock" {
  count      = var.enable_resource_lock ? 1 : 0
  name       = "${var.vnet_name}-lock"
  scope      = azurerm_virtual_network.this.id
  lock_level = var.lock_level
  notes      = "Lock to prevent accidental deletion of VNet ${var.vnet_name}"
}

# Diagnostic Settings for VNet
resource "azurerm_monitor_diagnostic_setting" "vnet_diagnostics" {
  count                      = var.diagnostic_settings.log_analytics_workspace_id != null || var.diagnostic_settings.storage_account_id != null ? 1 : 0
  name                       = "${var.vnet_name}-diagnostics"
  target_resource_id         = azurerm_virtual_network.this.id
  log_analytics_workspace_id = var.diagnostic_settings.log_analytics_workspace_id
  storage_account_id         = var.diagnostic_settings.storage_account_id
  eventhub_authorization_rule_id = var.diagnostic_settings.eventhub_authorization_rule_id
  eventhub_name              = var.diagnostic_settings.eventhub_name

  enabled_log {
    category = "VMProtectionAlerts"
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }

  metric {
    category = "AllMetrics"
    enabled  = true
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }
}

