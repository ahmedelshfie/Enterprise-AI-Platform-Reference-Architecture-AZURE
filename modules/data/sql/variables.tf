variable "resource_group_name" {
  type        = string
  description = "Resource group name"
}

variable "location" {
  type        = string
  description = "Azure region location"
}

variable "server_name" {
  type        = string
  description = "SQL server name"
}

variable "database_name" {
  type        = string
  description = "Database name"
}

variable "admin_login" {
  type        = string
  description = "SQL administrator login (deprecated - use Azure AD instead)"
  default     = null
}

variable "admin_password" {
  type        = string
  description = "SQL administrator password (deprecated - use Azure AD instead)"
  default     = null
  sensitive   = true
}

variable "azure_ad_administrator" {
  type = object({
    login_username = string
    object_id      = string
    tenant_id      = optional(string)
  })
  description = "Azure AD administrator configuration for SQL server"
  default     = null
}

variable "sku_name" {
  type        = string
  description = "Database SKU name (e.g., S0, P1, GP_Gen5_2)"
  default     = "S0"
}

variable "tags" {
  type        = map(string)
  description = "Resource tags"
}

variable "minimum_tls_version" {
  type        = string
  description = "Minimum TLS version required"
  default     = "1.2"
}

variable "public_network_access_enabled" {
  type        = bool
  description = "Allow public network access to SQL server"
  default     = false
}

variable "allowed_subnets" {
  type        = list(string)
  description = "List of subnet IDs allowed to access the SQL server"
  default     = []
}

variable "allowed_ips" {
  type        = list(string)
  description = "List of IP addresses or CIDR ranges allowed to access the SQL server"
  default     = []
}

variable "enable_audit_policy" {
  type        = bool
  description = "Enable SQL audit policy"
  default     = true
}

variable "audit_log_analytics_workspace_id" {
  type        = string
  description = "Log Analytics workspace ID for audit logs"
  default     = null
}

variable "audit_storage_account_id" {
  type        = string
  description = "Storage account ID for audit logs"
  default     = null
}

variable "audit_retention_days" {
  type        = number
  description = "Audit log retention in days"
  default     = 365
}

variable "enable_threat_detection" {
  type        = bool
  description = "Enable advanced threat detection"
  default     = true
}

variable "threat_detection_email_addresses" {
  type        = list(string)
  description = "Email addresses for threat detection alerts"
  default     = []
}

variable "threat_detection_weekly_report_enabled" {
  type        = bool
  description = "Enable weekly threat detection report"
  default     = true
}

variable "enable_vulnerability_assessment" {
  type        = bool
  description = "Enable vulnerability assessment"
  default     = true
}

variable "vulnerability_assessment_storage_account_id" {
  type        = string
  description = "Storage account ID for vulnerability assessment results"
  default     = null
}

variable "geo_backup_enabled" {
  type        = bool
  description = "Enable geo-redundant backup"
  default     = true
}

variable "long_term_retention" {
  type = object({
    weekly_retention    = number
    monthly_retention   = number
    year_retention      = number
    week_of_year        = number
  })
  description = "Long-term retention policy configuration"
  default     = null
}

variable "failover_group_id" {
  type        = string
  description = "Failover group ID for high availability"
  default     = null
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
