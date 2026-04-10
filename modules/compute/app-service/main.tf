
# Service Plan with zone redundancy for high availability
resource "azurerm_service_plan" "this" {
  name                = "${var.name}-plan"
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = var.os_type
  sku_name            = var.sku_name
  tags                = var.tags
  
  # Zone redundancy for production workloads
  zone_redundant      = true
  maximum_elastic_worker_count = 20
}

# App Service with comprehensive security hardening
resource "azurerm_linux_web_app" "this" {
  count                       = var.os_type == "Linux" ? 1 : 0
  name                        = var.name
  location                    = var.location
  resource_group_name         = var.resource_group_name
  service_plan_id             = azurerm_service_plan.this.id
  https_only                  = var.https_only
  client_affinity_enabled     = var.client_affinity_enabled
  public_network_access_enabled = var.public_network_access_enabled
  tags                        = var.tags

  identity {
    type         = var.managed_identity_type
    identity_ids = var.user_assigned_identity_ids
  }

  site_config {
    always_on                        = var.always_on
    minimum_tls_version              = var.minimum_tls_version
    ftps_state                       = var.ftps_state
    health_check_path                = var.health_check_path
    use_32_bit_worker                = false
    worker_count                     = 2
    
    # Security headers
    application_insights_connection_string = null
    
    # Container settings for Docker deployments
    dynamic "container_registry_info" {
      for_each = var.container_registry_info != null ? [var.container_registry_info] : []
      content {
        server_url = container_registry_info.value.server_url
        username   = container_registry_info.value.username
        password   = container_registry_info.value.password
      }
    }
    
    # IP Restrictions
    dynamic "ip_restriction" {
      for_each = var.ip_restrictions
      content {
        name        = ip_restriction.value.name
        ip_address  = ip_restriction.value.ip_address
        action      = ip_restriction.value.action
        priority    = ip_restriction.value.priority
        description = ip_restriction.value.description
      }
    }
    
    # SCM (Deployment) IP Restrictions
    dynamic "scm_ip_restriction" {
      for_each = var.scm_ip_restrictions
      content {
        name        = scm_ip_restriction.value.name
        ip_address  = scm_ip_restriction.value.ip_address
        action      = scm_ip_restriction.value.action
        priority    = scm_ip_restriction.value.priority
        description = scm_ip_restriction.value.description
      }
    }
    
    # CORS settings
    dynamic "cors" {
      for_each = var.cors_settings != null ? [var.cors_settings] : []
      content {
        allowed_origins     = cors.value.allowed_origins
        support_credentials = cors.value.support_credentials
      }
    }
    
    # Auto-heal settings
    dynamic "auto_heal_setting" {
      for_each = var.auto_heal_enabled && length(var.auto_heal_rules) > 0 ? var.auto_heal_rules : []
      content {
        dynamic "trigger" {
          for_each = [auto_heal_setting.value.trigger]
          content {
            dynamic "slow_request_rate" {
              for_each = trigger.value.slow_request_rate != null ? [trigger.value.slow_request_rate] : []
              content {
                time_window = slow_request_rate.value.time_window
                count       = slow_request_rate.value.count
              }
            }
            
            dynamic "status_code" {
              for_each = trigger.value.status_code != null ? [trigger.value.status_code] : []
              content {
                status_code = status_code.value.status_code
                count       = status_code.value.count
                time_window = status_code.value.time_window
              }
            }
            
            private_bytes_in_kb = trigger.value.private_bytes_in_kb
          }
        }
        
        dynamic "action" {
          for_each = [auto_heal_setting.value.action]
          content {
            action_type            = action.value.action_type
            custom_action          = action.value.custom_action
            minimum_process_memory = action.value.minimum_process_memory
          }
        }
      }
    }
  }

  app_settings = merge(var.app_settings, {
    "WEBSITE_HTTPLOGGING_RETENTION_DAYS" = "30"
    "APPINSIGHTS_INSTRUMENTATIONKEY"       = ""
  })

  lifecycle {
    ignore_changes = [
      app_settings["APPINSIGHTS_INSTRUMENTATIONKEY"]
    ]
  }
}

# Windows Web App variant
resource "azurerm_windows_web_app" "this_windows" {
  count                       = var.os_type == "Windows" ? 1 : 0
  name                        = var.name
  location                    = var.location
  resource_group_name         = var.resource_group_name
  service_plan_id             = azurerm_service_plan.this.id
  https_only                  = var.https_only
  client_affinity_enabled     = var.client_affinity_enabled
  public_network_access_enabled = var.public_network_access_enabled
  tags                        = var.tags

  identity {
    type         = var.managed_identity_type
    identity_ids = var.user_assigned_identity_ids
  }

  site_config {
    always_on                        = var.always_on
    minimum_tls_version              = var.minimum_tls_version
    ftps_state                       = var.ftps_state
    health_check_path                = var.health_check_path
    use_32_bit_worker                = false
    worker_count                     = 2
    
    dynamic "ip_restriction" {
      for_each = var.ip_restrictions
      content {
        name        = ip_restriction.value.name
        ip_address  = ip_restriction.value.ip_address
        action      = ip_restriction.value.action
        priority    = ip_restriction.value.priority
        description = ip_restriction.value.description
      }
    }
    
    dynamic "scm_ip_restriction" {
      for_each = var.scm_ip_restrictions
      content {
        name        = scm_ip_restriction.value.name
        ip_address  = scm_ip_restriction.value.ip_address
        action      = scm_ip_restriction.value.action
        priority    = scm_ip_restriction.value.priority
        description = scm_ip_restriction.value.description
      }
    }
  }

  app_settings = var.app_settings
}

# VNet Integration
resource "azurerm_web_app_virtual_network_swift_connection" "vnet_integration" {
  count          = var.vnet_integration_enabled && var.vnet_subnet_id != null ? 1 : 0
  app_service_id = var.os_type == "Linux" ? azurerm_linux_web_app.this[0].id : azurerm_windows_web_app.this_windows[0].id
  subnet_id      = var.vnet_subnet_id
}

# Backup Configuration
resource "azurerm_app_service_backup_configuration" "backup" {
  count            = var.backup_enabled && var.backup_storage_account_url != null ? 1 : 0
  app_service_name = var.name
  resource_group_name = var.resource_group_name
  
  storage_account_url = var.backup_storage_account_url
  frequency_interval_hours = var.backup_frequency_hours
  retention_period_days    = var.backup_retention_days
  keep_at_least_one_backup = true
}

# Resource lock
resource "azurerm_management_lock" "appservice_lock" {
  count      = var.enable_resource_lock ? 1 : 0
  name       = "${var.name}-lock"
  scope      = var.os_type == "Linux" ? azurerm_linux_web_app.this[0].id : azurerm_windows_web_app.this_windows[0].id
  lock_level = var.lock_level
  notes      = "Lock to prevent accidental deletion of App Service ${var.name}"
}

# Diagnostic Settings
resource "azurerm_monitor_diagnostic_setting" "appservice_diagnostics" {
  count                      = var.diagnostic_settings.log_analytics_workspace_id != null || var.diagnostic_settings.storage_account_id != null ? 1 : 0
  name                       = "${var.name}-diagnostics"
  target_resource_id         = var.os_type == "Linux" ? azurerm_linux_web_app.this[0].id : azurerm_windows_web_app.this_windows[0].id
  log_analytics_workspace_id = var.diagnostic_settings.log_analytics_workspace_id
  storage_account_id         = var.diagnostic_settings.storage_account_id
  eventhub_authorization_rule_id = var.diagnostic_settings.eventhub_authorization_rule_id
  eventhub_name              = var.diagnostic_settings.eventhub_name

  enabled_log {
    category = "AppServiceHTTPLogs"
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }

  enabled_log {
    category = "AppServiceConsoleLogs"
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }

  enabled_log {
    category = "AppServiceAppLogs"
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }

  enabled_log {
    category = "AppServiceFileAuditLogs"
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }

  enabled_log {
    category = "AppServiceAuditLogs"
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }

  enabled_log {
    category = "AppServiceIPSecAuditLogs"
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }

  enabled_log {
    category = "AppServicePlatformLogs"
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

