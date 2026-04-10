variable "name" {
  type        = string
  description = "Name of the storage account"
}

variable "resource_group_name" {
  type        = string
  description = "Resource group name"
}

variable "location" {
  type        = string
  description = "Azure region location"
}

variable "replication_type" {
  type        = string
  description = "Storage replication type (LRS, ZRS, GRS, RA-GRS)"
  default     = "GRS"
}

variable "tags" {
  type        = map(string)
  description = "Resource tags"
}

variable "enable_public_network_access" {
  type        = bool
  description = "Allow public network access to storage account"
  default     = false
}

variable "network_rules" {
  type = object({
    default_action             = string
    virtual_network_subnet_ids = list(string)
    ip_rules                   = list(string)
  })
  description = "Network rules for storage account"
  default = {
    default_action             = "Deny"
    virtual_network_subnet_ids = []
    ip_rules                   = []
  }
}

variable "minimum_tls_version" {
  type        = string
  description = "Minimum TLS version required"
  default     = "TLS1_2"
}

variable "enable_infrastructure_encryption" {
  type        = bool
  description = "Enable infrastructure encryption for double encryption"
  default     = true
}

variable "enable_blob_soft_delete" {
  type        = bool
  description = "Enable soft delete for blobs"
  default     = true
}

variable "blob_retention_days" {
  type        = number
  description = "Retention days for blob soft delete"
  default     = 7
}

variable "enable_container_soft_delete" {
  type        = bool
  description = "Enable soft delete for containers"
  default     = true
}

variable "container_retention_days" {
  type        = number
  description = "Retention days for container soft delete"
  default     = 7
}

variable "allowed_copy_scope" {
  type        = string
  description = "Allowed copy scope for storage account"
  default     = "PrivateLink"
}

variable "enable_secure_transfer" {
  type        = bool
  description = "Require secure transfer (HTTPS)"
  default     = true
}

variable "public_network_access_enabled" {
  type        = bool
  description = "Deprecated: Use enable_public_network_access instead"
  default     = false
}

variable "lifecycle_rules" {
  type = list(object({
    name    = string
    enabled = bool
    filters = optional(object({
      prefix_match   = list(string)
      blob_types     = list(string)
      min_age_to_day = number
    }))
    actions = object({
      delete_after_days_since_modification_greater_than = optional(number)
      tier_to_cool_after_days_since_modification_greater_than = optional(number)
      tier_to_archive_after_days_since_modification_greater_than = optional(number)
    })
  }))
  description = "Lifecycle management rules for blob storage"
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
  default     = true
}

variable "lock_level" {
  type        = string
  description = "Lock level (CanNotDelete or ReadOnly)"
  default     = "CanNotDelete"
}
