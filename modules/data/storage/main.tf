
resource "azurerm_storage_account" "this" {
  name                     = var.name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = var.replication_type
  min_tls_version          = var.minimum_tls_version
  tags                     = var.tags

  # Security configurations
  public_network_access_enabled = var.enable_public_network_access
  infrastructure_encryption_enabled = var.enable_infrastructure_encryption
  enable_https_traffic_only       = var.enable_secure_transfer
  allowed_copy_scope              = var.allowed_copy_scope

  # Network rules
  network_rules {
    default_action             = var.network_rules.default_action
    virtual_network_subnet_ids = var.network_rules.virtual_network_subnet_ids
    ip_rules                   = var.network_rules.ip_rules
  }

  # Blob soft delete settings
  blob_properties {
    versioning_enabled = true
    
    delete_retention_policy {
      days = var.blob_retention_days
    }

    container_delete_retention_policy {
      days = var.container_retention_days
    }
  }

  lifecycle_rule {
    for_each = { for rule in var.lifecycle_rules : rule.name => rule }
    
    name                = each.value.name
    enabled             = each.value.enabled
    prefix_match        = try(each.value.filters.prefix_match, [])
    blob_types          = try(each.value.filters.blob_types, ["blockBlob"])
    delete_after_days_since_modification_greater_than = try(each.value.actions.delete_after_days_since_modification_greater_than, null)
    tier_to_cool_after_days_since_modification_greater_than = try(each.value.actions.tier_to_cool_after_days_since_modification_greater_than, null)
    tier_to_archive_after_days_since_modification_greater_than = try(each.value.actions.tier_to_archive_after_days_since_modification_greater_than, null)
  }
}

# Resource lock to prevent accidental deletion
resource "azurerm_management_lock" "storage_lock" {
  count      = var.enable_resource_lock ? 1 : 0
  name       = "${var.name}-lock"
  scope      = azurerm_storage_account.this.id
  lock_level = var.lock_level
  notes      = "Lock to prevent accidental deletion of storage account ${var.name}"
}

# Diagnostic settings for audit logging
resource "azurerm_monitor_diagnostic_setting" "storage_diagnostics" {
  count                      = var.diagnostic_settings.log_analytics_workspace_id != null || var.diagnostic_settings.storage_account_id != null ? 1 : 0
  name                       = "${var.name}-diagnostics"
  target_resource_id         = azurerm_storage_account.this.id
  log_analytics_workspace_id = var.diagnostic_settings.log_analytics_workspace_id
  storage_account_id         = var.diagnostic_settings.storage_account_id
  eventhub_authorization_rule_id = var.diagnostic_settings.eventhub_authorization_rule_id
  eventhub_name              = var.diagnostic_settings.eventhub_name

  enabled_log {
    category = "StorageRead"
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }

  enabled_log {
    category = "StorageWrite"
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }

  enabled_log {
    category = "StorageDelete"
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }

  metric {
    category = "Capacity"
    enabled  = true
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }

  metric {
    category = "Transaction"
    enabled  = true
    retention_policy {
      enabled = true
      days    = var.diagnostic_settings.retention_policy_days
    }
  }
}

