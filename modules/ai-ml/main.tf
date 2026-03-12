
resource "azurerm_cognitive_account" "openai" {
  name                  = var.openai_name
  location              = var.location
  resource_group_name   = var.resource_group_name
  kind                  = "OpenAI"
  sku_name              = var.openai_sku_name
  custom_subdomain_name = var.openai_name
  tags                  = var.tags
}

resource "azurerm_storage_account" "model" {
  name                     = var.model_storage_account_name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  min_tls_version          = "TLS1_2"
  tags                     = var.tags
}

resource "azurerm_machine_learning_workspace" "this" {
  name                    = var.ml_workspace_name
  location                = var.location
  resource_group_name     = var.resource_group_name
  application_insights_id = var.application_insights_id
  key_vault_id            = var.key_vault_id
  storage_account_id      = azurerm_storage_account.model.id
  tags                    = var.tags

  identity {
    type = "SystemAssigned"
  }
}

