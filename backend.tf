terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate"
    storage_account_name = "tfstateahmed001"
    container_name       = "tfstate"
    key                  = "production.terraform.tfstate"

    use_azuread_auth = true
    use_cli          = true
    tenant_id        = "8b0669ba-b1f6-4c94-b8c8-a6973f4ad32a"
    subscription_id  = "e1987c2d-5636-4504-90a4-c0d682f4df1d"
  }
}