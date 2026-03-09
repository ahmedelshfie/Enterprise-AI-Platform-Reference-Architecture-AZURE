terraform {
  required_version = ">= 1.6.0"
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

provider "azuread" {}

locals {
  name_prefix = lower(replace("${var.project_name}-${var.environment}", " ", "-"))

  common_tags = merge(var.tags, {
    environment = var.environment
    project     = var.project_name
  })
}

module "hub" {
  source              = "../../modules/networking/hub"
  resource_group_name = "rg-${local.name_prefix}-hub"
  location            = var.primary_location
  vnet_name           = "vnet-${local.name_prefix}-hub"
  address_space       = ["10.0.0.0/16"]
  subnets = {
    AzureFirewallSubnet = { address_prefixes = ["10.0.1.0/24"] }
    AzureBastionSubnet  = { address_prefixes = ["10.0.2.0/24"] }
    private-endpoints   = { address_prefixes = ["10.0.3.0/24"] }
  }
  tags = local.common_tags
}

module "spoke" {
  source              = "../../modules/networking/spoke"
  resource_group_name = "rg-${local.name_prefix}-spoke"
  location            = var.primary_location
  vnet_name           = "vnet-${local.name_prefix}-spoke"
  address_space       = ["10.1.0.0/16"]
  hub_vnet_id         = module.hub.vnet_id
  subnets = {
    aks       = { address_prefixes = ["10.1.1.0/24"] }
    appsvc    = { address_prefixes = ["10.1.2.0/24"] }
    functions = { address_prefixes = ["10.1.3.0/24"] }
    data      = { address_prefixes = ["10.1.4.0/24"] }
  }
  tags = local.common_tags
}

module "private_dns" {
  source              = "../../modules/networking/private-dns"
  resource_group_name = module.hub.resource_group_name
  vnet_id             = module.hub.vnet_id
  zone_names = [
    "privatelink.vaultcore.azure.net",
    "privatelink.openai.azure.com",
    "privatelink.azurewebsites.net",
    "privatelink.blob.core.windows.net",
    "privatelink.database.windows.net"
  ]
  tags = local.common_tags
}

module "firewall" {
  source                   = "../../modules/networking/firewall"
  name                     = "fw-${local.name_prefix}"
  location                 = var.primary_location
  resource_group_name      = module.hub.resource_group_name
  azure_firewall_subnet_id = module.hub.subnet_ids["AzureFirewallSubnet"]
  tags                     = local.common_tags
}

module "identity_governance" {
  source              = "../../modules/identity-governance"
  resource_group_name = "rg-${local.name_prefix}-governance"
  location            = var.primary_location
  enable_delete_lock  = true
  tags                = local.common_tags
}

module "observability" {
  source              = "../../modules/observability"
  workspace_name      = "law-${replace(local.name_prefix, "-", "")}"
  app_insights_name   = "appi-${replace(local.name_prefix, "-", "")}"
  location            = var.primary_location
  resource_group_name = module.spoke.resource_group_name
  tags                = local.common_tags
}

module "keyvault" {
  source                        = "../../modules/security/keyvault"
  name                          = substr("kv${replace(local.name_prefix, "-", "")}", 0, 24)
  location                      = var.primary_location
  resource_group_name           = module.spoke.resource_group_name
  tenant_id                     = var.tenant_id
  public_network_access_enabled = false
  tags                          = local.common_tags
}

module "acr" {
  source              = "../../modules/compute/acr"
  name                = substr("acr${replace(local.name_prefix, "-", "")}", 0, 50)
  resource_group_name = module.spoke.resource_group_name
  location            = var.primary_location
  tags                = local.common_tags
}

module "app_service" {
  source              = "../../modules/compute/app-service"
  name                = substr("app-${local.name_prefix}", 0, 60)
  location            = var.primary_location
  resource_group_name = module.spoke.resource_group_name
  app_settings = {
    KEY_VAULT_URI = module.keyvault.vault_uri
  }
  tags = local.common_tags
}

module "functions" {
  source               = "../../modules/compute/functions"
  name                 = substr("func-${local.name_prefix}", 0, 60)
  storage_account_name = substr("stfunc${replace(local.name_prefix, "-", "")}", 0, 24)
  location             = var.primary_location
  resource_group_name  = module.spoke.resource_group_name
  app_settings = {
    KEY_VAULT_URI = module.keyvault.vault_uri
  }
  tags = local.common_tags
}

module "aks" {
  source                     = "../../modules/compute/aks"
  name                       = "aks-${local.name_prefix}"
  location                   = var.primary_location
  resource_group_name        = module.spoke.resource_group_name
  dns_prefix                 = "aks-${replace(local.name_prefix, "-", "")}"
  subnet_id                  = module.spoke.subnet_ids["aks"]
  log_analytics_workspace_id = module.observability.log_analytics_workspace_id
  tags                       = local.common_tags
}

module "storage" {
  source              = "../../modules/data/storage"
  name                = substr("st${replace(local.name_prefix, "-", "")}data", 0, 24)
  resource_group_name = module.spoke.resource_group_name
  location            = var.primary_location
  replication_type    = "GRS"
  tags                = local.common_tags
}

module "redis" {
  source              = "../../modules/data/redis"
  name                = substr("redis-${local.name_prefix}", 0, 63)
  resource_group_name = module.spoke.resource_group_name
  location            = var.primary_location
  tags                = local.common_tags
}

module "cosmosdb" {
  source              = "../../modules/data/cosmosdb"
  name                = substr("cosmos-${replace(local.name_prefix, "-", "")}", 0, 44)
  resource_group_name = module.spoke.resource_group_name
  location            = var.primary_location
  tags                = local.common_tags
}

module "sql" {
  source              = "../../modules/data/sql"
  resource_group_name = module.spoke.resource_group_name
  location            = var.primary_location
  server_name         = substr("sql-${replace(local.name_prefix, "-", "")}", 0, 63)
  database_name       = "appdb"
  admin_login         = var.sql_admin_login
  admin_password      = var.sql_admin_password
  tags                = local.common_tags
}

module "ai_ml" {
  source                     = "../../modules/ai-ml"
  resource_group_name        = module.spoke.resource_group_name
  location                   = var.primary_location
  openai_name                = substr("aoai-${replace(local.name_prefix, "-", "")}", 0, 24)
  model_storage_account_name = substr("st${replace(local.name_prefix, "-", "")}ml", 0, 24)
  ml_workspace_name          = "mlw-${local.name_prefix}"
  application_insights_id    = module.observability.application_insights_id
  key_vault_id               = module.keyvault.id
  tags                       = local.common_tags
}

module "waf" {
  source              = "../../modules/security/waf"
  profile_name        = "afd-${local.name_prefix}"
  waf_policy_name     = "waf-${local.name_prefix}"
  resource_group_name = module.spoke.resource_group_name
  tags                = local.common_tags
}

module "defender" {
  source = "../../modules/security/defender"
}

module "dr_region" {
  source              = "../../modules/dr-region"
  resource_group_name = "rg-${local.name_prefix}-dr"
  location            = var.dr_location
  tags                = local.common_tags
}