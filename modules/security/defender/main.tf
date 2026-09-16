
# Microsoft Defender for Cloud - Comprehensive Security Coverage

# Security Contact Configuration
resource "azurerm_security_center_contact" "security_contact" {
  count = var.email_security_contact != null ? 1 : 0
  
  email   = var.email_security_contact
  phone   = var.phone_security_contact
  alert_notifications = var.alert_notifications_enabled
  alerts_to_admins    = var.contact_security_admin
}

# Auto-provisioning Configuration
resource "azurerm_security_center_auto_provisioning" "auto_provision" {
  auto_provision = var.auto_provisioning_enabled
}

# Defender for Virtual Machines
resource "azurerm_security_center_subscription_pricing" "vm_pricing" {
  count             = var.enable_defender_for_vms ? 1 : 0
  tier              = "Standard"
  resource_type     = "VirtualMachines"
  subplan           = "PerCore"
}

# Defender for Storage Accounts
resource "azurerm_security_center_subscription_pricing" "storage_pricing" {
  count             = var.enable_defender_for_storage ? 1 : 0
  tier              = "Standard"
  resource_type     = "StorageAccounts"
  
  dynamic "extension" {
    for_each = var.enable_defender_for_storage ? [1] : []
    content {
      name = "OnUploadMalwareScanning"
      data = jsonencode({
        "CapGB" = 5000
      })
    }
  }
}

# Defender for SQL Servers
resource "azurerm_security_center_subscription_pricing" "sql_pricing" {
  count             = var.enable_defender_for_sql_servers ? 1 : 0
  tier              = "Standard"
  resource_type     = "SqlServers"
}

# Defender for App Services
resource "azurerm_security_center_subscription_pricing" "app_service_pricing" {
  count             = var.enable_defender_for_app_services ? 1 : 0
  tier              = "Standard"
  resource_type     = "AppServices"
}

# Defender for Containers (AKS)
resource "azurerm_security_center_subscription_pricing" "containers_pricing" {
  count             = var.enable_defender_for_containers ? 1 : 0
  tier              = "Standard"
  resource_type     = "KubernetesService"
}

# Defender for Key Vault
resource "azurerm_security_center_subscription_pricing" "keyvault_pricing" {
  count             = var.enable_defender_for_keyvault ? 1 : 0
  tier              = "Standard"
  resource_type     = "KeyVaults"
}

# Defender for DNS
resource "azurerm_security_center_subscription_pricing" "dns_pricing" {
  count             = var.enable_defender_for_dns ? 1 : 0
  tier              = "Standard"
  resource_type     = "Dns"
}

# Defender for APIs
resource "azurerm_security_center_subscription_pricing" "apis_pricing" {
  count             = var.enable_defender_for_apis ? 1 : 0
  tier              = "Standard"
  resource_type     = "ApiService"
}

# Defender for Cosmos DB
resource "azurerm_security_center_subscription_pricing" "cosmosdb_pricing" {
  count             = var.enable_defender_for_cosmosdb ? 1 : 0
  tier              = "Standard"
  resource_type     = "CosmosDbs"
}

# Defender for Open Source Relational Databases
resource "azurerm_security_center_subscription_pricing" "oss_db_pricing" {
  count             = var.enable_defender_for_open_source_relational_db ? 1 : 0
  tier              = "Standard"
  resource_type     = "OpenSourceRelationalDatabases"
}

# Continuous Export to Event Hub (optional)
resource "azurerm_security_center_automation" "export_alerts" {
  count               = var.export_to_eventhub_enabled && var.eventhub_authorization_rule_id != null ? 1 : 0
  name                = "ExportSecurityAlerts"
  location            = "East US" # Required by the resource
  resource_group_name = var.continuous_export_resource_group
  
  action {
    type              = "EventHub"
    event_hub_resource_id = var.eventhub_authorization_rule_id
    event_hub_name        = var.eventhub_name
  }
  
  source {
    event_source = "SecureScores"
    event_source_filter {
      property = "type"
      values   = ["Microsoft.Security/secureScores"]
    }
  }
  
  source {
    event_source = "Assessments"
    event_source_filter {
      property = "metadata.name"
      values   = ["*"]
    }
  }
  
  source {
    event_source = "Alerts"
    event_source_filter {
      property = "severity"
      values   = ["High", "Medium"]
    }
  }
  
  scopes = [
    "/subscriptions/${data.azurerm_client_config.current.subscription_id}"
  ]
}

data "azurerm_client_config" "current" {}

# Regulatory Compliance Settings
resource "azurerm_security_center_setting" "regulatory_compliance" {
  count      = var.enable_regulatory_compliance_dashboard ? 1 : 0
  setting_name = "MCAS"
  enabled      = true
}

# Enable Standard pricing for any other uncovered resource types
resource "azurerm_security_center_subscription_pricing" "all_other_resources" {
  tier          = "Standard"
  resource_type = "Containers"
}

