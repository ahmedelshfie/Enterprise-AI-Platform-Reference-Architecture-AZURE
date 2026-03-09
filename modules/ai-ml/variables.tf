variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "openai_name" { type = string }
variable "openai_sku_name" {
  type    = string
  default = "S0"
}
variable "model_storage_account_name" { type = string }
variable "ml_workspace_name" { type = string }
variable "application_insights_id" { type = string }
variable "key_vault_id" { type = string }
variable "tags" { type = map(string) }
