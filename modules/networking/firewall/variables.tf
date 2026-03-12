variable "name" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "azure_firewall_subnet_id" { type = string }
variable "sku_tier" {
  type    = string
  default = "Standard"
}
variable "tags" { type = map(string) }
