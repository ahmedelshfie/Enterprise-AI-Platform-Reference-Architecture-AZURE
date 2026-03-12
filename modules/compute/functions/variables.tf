variable "name" { type = string }
variable "storage_account_name" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "sku_name" {
  type    = string
  default = "EP1"
}
variable "app_settings" {
  type    = map(string)
  default = {}
}
variable "tags" { type = map(string) }
