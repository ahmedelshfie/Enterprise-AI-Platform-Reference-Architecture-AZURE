variable "tags" {
  type        = map(string)
  description = "Resource tags"
  default     = {}
}

variable "enable_defender_for_vms" {
  type        = bool
  description = "Enable Microsoft Defender for Virtual Machines"
  default     = true
}

variable "enable_defender_for_storage" {
  type        = bool
  description = "Enable Microsoft Defender for Storage Accounts"
  default     = true
}

variable "enable_defender_for_sql_servers" {
  type        = bool
  description = "Enable Microsoft Defender for SQL Servers"
  default     = true
}

variable "enable_defender_for_app_services" {
  type        = bool
  description = "Enable Microsoft Defender for App Services"
  default     = true
}

variable "enable_defender_for_containers" {
  type        = bool
  description = "Enable Microsoft Defender for Containers (AKS)"
  default     = true
}

variable "enable_defender_for_keyvault" {
  type        = bool
  description = "Enable Microsoft Defender for Key Vault"
  default     = true
}

variable "enable_defender_for_dns" {
  type        = bool
  description = "Enable Microsoft Defender for DNS"
  default     = true
}

variable "enable_defender_for_apis" {
  type        = bool
  description = "Enable Microsoft Defender for APIs"
  default     = false
}

variable "enable_defender_for_cosmosdb" {
  type        = bool
  description = "Enable Microsoft Defender for Cosmos DB"
  default     = true
}

variable "enable_defender_for_open_source_relational_db" {
  type        = bool
  description = "Enable Microsoft Defender for Open Source Relational Databases"
  default     = true
}

variable "email_security_contact" {
  type        = string
  description = "Email address for security alerts"
  default     = null
}

variable "phone_security_contact" {
  type        = string
  description = "Phone number for security alerts"
  default     = null
}

variable "alert_notifications_enabled" {
  type        = bool
  description = "Enable email notifications for security alerts"
  default     = true
}

variable "auto_provisioning_enabled" {
  type        = bool
  description = "Enable auto-provisioning of Log Analytics agent"
  default     = true
}

variable "export_to_eventhub_enabled" {
  type        = bool
  description = "Enable export of security alerts to Event Hub"
  default     = false
}

variable "eventhub_authorization_rule_id" {
  type        = string
  description = "Event Hub authorization rule ID for exporting alerts"
  default     = null
}

variable "eventhub_name" {
  type        = string
  description = "Event Hub name for exporting alerts"
  default     = null
}

variable "continuous_export_resource_group" {
  type        = string
  description = "Resource group for continuous export"
  default     = null
}

variable "enable_regulatory_compliance_dashboard" {
  type        = bool
  description = "Enable regulatory compliance dashboard"
  default     = true
}

variable "contact_security_admin" {
  type        = bool
  description = "Send alerts to subscription security admins"
  default     = true
}
