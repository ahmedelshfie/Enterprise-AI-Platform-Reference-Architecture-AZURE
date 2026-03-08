terraform {
  required_version = ">= 1.6.0"
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

locals {
  name_prefix = lower(replace("${var.project_name}-dr", " ", "-"))
  tags = merge(var.tags, {
    environment = "dr"
  })
}

module "dr_region" {
  source              = "../../modules/dr-region"
  resource_group_name = "rg-${local.name_prefix}"
  location            = var.dr_location
  tags                = local.tags
}

module "dr_spoke" {
  source              = "../../modules/networking/spoke"
  resource_group_name = module.dr_region.resource_group_name
  location            = var.dr_location
  vnet_name           = "vnet-${local.name_prefix}"
  address_space       = ["10.11.0.0/16"]
  hub_vnet_id         = var.primary_hub_vnet_id
  subnets = {
    aks       = { address_prefixes = ["10.11.1.0/24"] }
    appsvc    = { address_prefixes = ["10.11.2.0/24"] }
    functions = { address_prefixes = ["10.11.3.0/24"] }
    data      = { address_prefixes = ["10.11.4.0/24"] }
  }
  tags = local.tags
}

module "dr_app_service" {
  source              = "../../modules/compute/app-service"
  name                = substr("app-${local.name_prefix}", 0, 60)
  location            = var.dr_location
  resource_group_name = module.dr_region.resource_group_name
  tags                = local.tags
}

module "dr_functions" {
  source               = "../../modules/compute/functions"
  name                 = substr("func-${local.name_prefix}", 0, 60)
  storage_account_name = substr("stfunc${replace(local.name_prefix, "-", "")}", 0, 24)
  location             = var.dr_location
  resource_group_name  = module.dr_region.resource_group_name
  tags                 = local.tags
}

module "dr_aks" {
  source                     = "../../modules/compute/aks"
  name                       = "aks-${local.name_prefix}"
  location                   = var.dr_location
  resource_group_name        = module.dr_region.resource_group_name
  dns_prefix                 = "aks-${replace(local.name_prefix, "-", "")}"
  subnet_id                  = module.dr_spoke.subnet_ids["aks"]
  log_analytics_workspace_id = var.log_analytics_workspace_id
  tags                       = local.tags
}
