
# SQL Server with Azure AD authentication and security hardening
resource "azurerm_mssql_server" "this" {
  name                         = var.server_name
  resource_group_name          = var.resource_group_name
  location                     = var.location
  version                      = "12.0"
  minimum_tls_version          = var.minimum_tls_version
  public_network_access_enabled = var.public_network_access_enabled
  tags                         = var.tags

  # Azure AD Administrator (preferred over SQL auth)
  dynamic "azuread_administrator" {
    for_each = var.azure_ad_administrator != null ? [var.azure_ad_administrator] : []
    content {
      login_username = azuread_administrator.value.login_username
      object_id      = azuread_administrator.value.object_id
      tenant_id      = coalesce(azuread_administrator.value.tenant_id, data.azurerm_client_config.current.tenant_id)
    }
  }

  # Fallback to SQL authentication only if Azure AD is not configured
  # DEPRECATED: Use Azure AD authentication instead
  administrator_login          = var.admin_login
  administrator_login_password = var.admin_password

  lifecycle {
    precondition {
      condition     = var.azure_ad_administrator != null || (var.admin_login != null && var.admin_password != null)
      error_message = "Either azure_ad_administrator or admin_login/admin_password must be provided. Azure AD authentication is recommended."
    }
  }
}

data "azurerm_client_config" "current" {}

# Firewall rules for allowed subnets (Virtual Network rules)
resource "azurerm_mssql_virtual_network_rule" "subnet_rules" {
  for_each = toset(var.allowed_subnets)

  name      = "vnet-rule-${basename(each.key)}"
  server_id = azurerm_mssql_server.this.id
  subnet_id = each.key
}

# Firewall rules for allowed IP addresses
resource "azurerm_mssql_firewall_rule" "ip_rules" {
  for_each = toset(var.allowed_ips)

  name             = "ip-rule-${replace(replace(each.key, ".", "-"), "/", "-")}"
  server_id        = azurerm_mssql_server.this.id
  start_ip_address = each.key
  end_ip_address   = each.key
}

# SQL Database
resource "azurerm_mssql_database" "this" {
  name      = var.database_name
  server_id = azurerm_mssql_server.this.id
  sku_name  = var.sku_name
  tags      = var.tags

  # Backup configuration
  geo_backup_enabled = var.geo_backup_enabled

  # Long-term retention policy
  dynamic "long_term_retention_policy" {
    for_each = var.long_term_retention != null ? [var.long_term_retention] : []
    content {
      weekly_retention  = long_term_retention.value.weekly_retention
      monthly_retention = long_term_retention.value.monthly_retention
      year_retention    = long_term_retention.value.year_retention
      week_of_year      = long_term_retention.value.week_of_year
    }
  }
}

# Advanced Threat Detection
resource "azurerm_mssql_database_security_alert_policy" "threat_detection" {
  count      = var.enable_threat_detection ? 1 : 0
  database_id = azurerm_mssql_database.this.id
  
  state              = "Enabled"
  email_addresses    = var.threat_detection_email_addresses
  email_account_admins = true
  retention_days     = var.audit_retention_days
  disabled_alerts    = []
  
  # Weekly report
  weekly_report_enabled = var.threat_detection_weekly_report_enabled
}

# Audit Policy
resource "azurerm_mssql_database_audit_policy" "audit" {
  count      = var.enable_audit_policy ? 1 : 0
  database_id = azurerm_mssql_database.this.id
  
  state                        = "Enabled"
  storage_endpoint             = var.audit_storage_account_id != null ? "https://${var.audit_storage_account_id}.blob.core.windows.net/" : null
  storage_account_access_key   = var.audit_storage_account_id != null ? data.azurerm_storage_account.audit[0].primary_access_key : null
  log_analytics_workspace_id   = var.audit_log_analytics_workspace_id
  retention_days               = var.audit_retention_days
  
  audit_actions_in_group = [
    "DATABASE_OBJECT_CHANGE_GROUP",
    "SCHEMA_OBJECT_CHANGE_GROUP",
    "SUCCESSFUL_DATABASE_AUTHENTICATION_GROUP",
    "FAILED_DATABASE_AUTHENTICATION_GROUP",
    "DATABASE_LOGOUT_GROUP",
    "DATABASE_ROLE_MEMBER_CHANGE_GROUP",
    "DATABASE_PERMISSION_CHANGE_GROUP",
    "DATABASE_OBJECT_OWNERSHIP_CHANGE_GROUP",
    "DATABASE_OBJECT_TAKE_OWNERSHIP_GROUP",
    "DATABASE_PRINCIPAL_IMPERSONATION_GROUP",
    "DATABASE_OBJECT_ACCESS_GROUP",
    "DATABASE_OPERATION_GROUP"
  ]
}

data "azurerm_storage_account" "audit" {
  count               = var.audit_storage_account_id != null ? 1 : 0
  name                = split("/", var.audit_storage_account_id)[8]
  resource_group_name = split("/", var.audit_storage_account_id)[4]
}

# Vulnerability Assessment
resource "azurerm_mssql_database_vulnerability_assessment_rule_baseline" "va_baseline" {
  count      = var.enable_vulnerability_assessment ? 1 : 0
  database_id = azurerm_mssql_database.this.id
  rule_id     = "VA2000" # Example baseline rule
  
  baseline_result = [
    "master"
  ]
}

resource "azurerm_mssql_server_vulnerability_assessment" "server_va" {
  count      = var.enable_vulnerability_assessment && var.vulnerability_assessment_storage_account_id != null ? 1 : 0
  server_id  = azurerm_mssql_server.this.id
  
  storage_container_path = "https://${var.vulnerability_assessment_storage_account_id}.blob.core.windows.net/sql-vulnerability-assessments"
  storage_account_access_key = data.azurerm_storage_account.va_storage[0].primary_access_key
  recurring_scans {
    enabled                   = true
    scan_interval_in_days     = 7
    email_subscription_admins = true
    emails                    = var.threat_detection_email_addresses
  }
}

data "azurerm_storage_account" "va_storage" {
  count               = var.enable_vulnerability_assessment && var.vulnerability_assessment_storage_account_id != null ? 1 : 0
  name                = split("/", var.vulnerability_assessment_storage_account_id)[8]
  resource_group_name = split("/", var.vulnerability_assessment_storage_account_id)[4]
}

# Resource lock to prevent accidental deletion
resource "azurerm_management_lock" "sql_lock" {
  count      = var.enable_resource_lock ? 1 : 0
  name       = "${var.server_name}-lock"
  scope      = azurerm_mssql_server.this.id
  lock_level = var.lock_level
  notes      = "Lock to prevent accidental deletion of SQL server ${var.server_name}"
}

# Diagnostic settings for comprehensive logging
resource "azurerm_monitor_diagnostic_setting" "sql_diagnostics" {
  count                      = var.diagnostic_settings.log_analytics_workspace_id != null || var.diagnostic_settings.storage_account_id != null ? 1 : 0
  name                       = "${var.server_name}-diagnostics"
  target_resource_id         = azurerm_mssql_server.this.id
  log_analytics_workspace_id = var.diagnostic_settings.log_analytics_workspace_id
  storage_account_id         = var.diagnostic_settings.storage_account_id
  eventhub_authorization_rule_id = var.diagnostic_settings.eventhub_authorization_rule_id
  eventhub_name              = var.diagnostic_settings.eventhub_name

  enabled_log {
    category = "SQLSecurityAuditEvents"
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }

  enabled_log {
    category = "DatabaseWaitStats"
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }

  enabled_log {
    category = "QueryStoreRuntimeStatistics"
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }

  enabled_log {
    category = "QueryStorePlanForces"
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }

  metric {
    category = "Basic"
    enabled  = true
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }

  metric {
    category = "InstanceAndAppResourceUsage"
    enabled  = true
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }

  metric {
    category = "Deadlocks"
    enabled  = true
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }

  metric {
    category = "UserErrors"
    enabled  = true
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }

  metric {
    category = "BlockerBlames"
    enabled  = true
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }
}

