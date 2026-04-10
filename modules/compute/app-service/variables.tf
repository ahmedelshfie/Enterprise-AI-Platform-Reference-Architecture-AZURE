variable "name" {
  type        = string
  description = "Name of the App Service"
}

variable "location" {
  type        = string
  description = "Azure region location"
}

variable "resource_group_name" {
  type        = string
  description = "Resource group name"
}

variable "os_type" {
  type        = string
  description = "Operating system type (Linux or Windows)"
  default     = "Linux"
}

variable "sku_name" {
  type        = string
  description = "Service Plan SKU name (e.g., P1v3, S1, B1)"
  default     = "P1v3"
}

variable "app_settings" {
  type        = map(string)
  description = "Application settings key-value pairs"
  default     = {}
}

variable "tags" {
  type        = map(string)
  description = "Resource tags"
}

variable "https_only" {
  type        = bool
  description = "Force HTTPS-only traffic"
  default     = true
}

variable "always_on" {
  type        = bool
  description = "Keep the app always loaded"
  default     = true
}

variable "minimum_tls_version" {
  type        = string
  description = "Minimum TLS version required"
  default     = "1.2"
}

variable "ftps_state" {
  type        = string
  description = "FTPS state (AllAllowed, Disabled, FtpsOnly)"
  default     = "Disabled"
}

variable "client_affinity_enabled" {
  type        = bool
  description = "Enable client affinity for sticky sessions"
  default     = false
}

variable "public_network_access_enabled" {
  type        = bool
  description = "Allow public network access"
  default     = true
}

variable "vnet_integration_enabled" {
  type        = bool
  description = "Enable VNet integration"
  default     = false
}

variable "vnet_subnet_id" {
  type        = string
  description = "Subnet ID for VNet integration"
  default     = null
}

variable "ip_restrictions" {
  type = list(object({
    name         = string
    ip_address   = string
    action       = optional(string, "Allow")
    priority     = number
    description  = optional(string)
  }))
  description = "IP restriction rules"
  default     = []
}

variable "cors_settings" {
  type = object({
    allowed_origins    = list(string)
    support_credentials = optional(bool, false)
  })
  description = "CORS settings"
  default     = null
}

variable "managed_identity_type" {
  type        = string
  description = "Managed identity type (SystemAssigned, UserAssigned, SystemAssigned,UserAssigned)"
  default     = "SystemAssigned"
}

variable "user_assigned_identity_ids" {
  type        = list(string)
  description = "List of user-assigned managed identity resource IDs"
  default     = []
}

variable "auth_enabled" {
  type        = bool
  description = "Enable authentication/authorization"
  default     = false
}

variable "auth_settings" {
  type = object({
    issuer                       = optional(string)
    token_store_enabled          = optional(bool, false)
    additional_login_params      = optional(map(string), {})
    allowed_external_redirect_urls = optional(list(string), [])
    runtime_version              = optional(string)
    auto_upgrade_minor_version   = optional(bool, true)
  })
  description = "Authentication settings"
  default     = {}
}

variable "scm_ip_restrictions" {
  type = list(object({
    name         = string
    ip_address   = string
    action       = optional(string, "Allow")
    priority     = number
    description  = optional(string)
  }))
  description = "SCM (deployment) IP restriction rules"
  default     = []
}

variable "backup_enabled" {
  type        = bool
  description = "Enable automatic backups"
  default     = false
}

variable "backup_storage_account_url" {
  type        = string
  description = "Storage account SAS URL for backups"
  default     = null
}

variable "backup_frequency_hours" {
  type        = number
  description = "Backup frequency in hours"
  default     = 24
}

variable "backup_retention_days" {
  type        = number
  description = "Number of days to retain backups"
  default     = 30
}

variable "slot_swap_enabled" {
  type        = bool
  description = "Enable deployment slot swap"
  default     = true
}

variable "deployment_slots" {
  type        = number
  description = "Number of deployment slots"
  default     = 0
}

variable "auto_heal_enabled" {
  type        = bool
  description = "Enable auto-heal for application issues"
  default     = false
}

variable "auto_heal_rules" {
  type = list(object({
    trigger = object({
      slow_request_rate = optional(object({
        time_window = string
        count       = number
      }))
      private_bytes_in_kb = optional(number)
      status_code         = optional(object({
        status_code = number
        count       = number
        time_window = string
      }))
    })
    action = object({
      action_type     = string
      custom_action   = optional(string)
      minimum_process_memory = optional(string)
    })
  }))
  description = "Auto-heal rules configuration"
  default     = []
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

variable "enable_resource_lock" {
  type        = bool
  description = "Enable resource lock to prevent accidental deletion"
  default     = false
}

variable "lock_level" {
  type        = string
  description = "Lock level (CanNotDelete or ReadOnly)"
  default     = "CanNotDelete"
}

variable "health_check_path" {
  type        = string
  description = "Health check endpoint path"
  default     = null
}

variable "container_registry_info" {
  type = object({
    server_url  = string
    username    = optional(string)
    password    = optional(string)
  })
  description = "Container registry information for Docker deployments"
  default     = null
  sensitive   = true
}
