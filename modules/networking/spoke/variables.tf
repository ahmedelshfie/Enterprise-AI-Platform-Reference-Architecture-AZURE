variable "resource_group_name" {
  type        = string
  description = "Resource group name"
}

variable "location" {
  type        = string
  description = "Azure region location"
}

variable "vnet_name" {
  type        = string
  description = "Virtual network name"
}

variable "address_space" {
  type        = list(string)
  description = "Address space for the VNet"
}

variable "hub_vnet_id" {
  type        = string
  description = "Hub virtual network ID for peering"
}

variable "subnets" {
  type = map(object({
    address_prefixes                             = list(string)
    service_endpoints                           = optional(list(string), [])
    private_endpoint_network_policies_enabled   = optional(bool, true)
    private_link_service_network_policies_enabled = optional(bool, true)
    delegation = optional(list(object({
      name = string
      service_delegation = object({
        name    = string
        actions = optional(list(string), [])
      })
    })), [])
  }))
  description = "Subnet configurations"
}

variable "tags" {
  type        = map(string)
  description = "Resource tags"
}

variable "enable_ddos_protection" {
  type        = bool
  description = "Enable DDoS protection plan"
  default     = false
}

variable "ddos_protection_plan_id" {
  type        = string
  description = "DDoS protection plan ID"
  default     = null
}

variable "dns_servers" {
  type        = list(string)
  description = "Custom DNS servers for the VNet"
  default     = []
}

variable "enable_nsg" {
  type        = bool
  description = "Enable Network Security Groups for subnets"
  default     = true
}

variable "nsg_rules" {
  type = map(object({
    priority                       = number
    direction                      = string
    access                         = string
    protocol                       = string
    source_port_range             = optional(string, "*")
    destination_port_range        = optional(string, "*")
    source_address_prefix         = optional(string, "*")
    destination_address_prefix    = optional(string, "*")
    source_port_ranges            = optional(list(string), [])
    destination_port_ranges       = optional(list(string), [])
    source_address_prefixes       = optional(list(string), [])
    destination_address_prefixes  = optional(list(string), [])
    description                   = optional(string)
  }))
  description = "NSG security rules"
  default     = {}
}

variable "enable_udr" {
  type        = bool
  description = "Enable User Defined Routes for subnets"
  default     = false
}

variable "udr_routes" {
  type = map(object({
    address_prefix     = string
    next_hop_type      = string
    next_hop_ip_address = optional(string)
  }))
  description = "User defined route table routes"
  default     = {}
}

variable "enable_vnet_peering_with_hub" {
  type        = bool
  description = "Enable VNet peering with hub"
  default     = true
}

variable "enable_gateway_transit" {
  type        = bool
  description = "Enable gateway transit for VNet peering"
  default     = false
}

variable "use_remote_gateways" {
  type        = bool
  description = "Use remote gateways for VNet peering"
  default     = false
}

variable "enable_resource_lock" {
  type        = bool
  description = "Enable resource lock on VNet"
  default     = false
}

variable "lock_level" {
  type        = string
  description = "Lock level (CanNotDelete or ReadOnly)"
  default     = "CanNotDelete"
}

variable "diagnostic_settings" {
  type = object({
    log_analytics_workspace_id = optional(string)
    storage_account_id         = optional(string)
    eventhub_authorization_rule_id = optional(string)
    eventhub_name              = optional(string)
    retention_policy_days      = optional(number, 30)
  })
  description = "Diagnostic settings configuration"
  default     = {}
}
