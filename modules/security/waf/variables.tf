variable "profile_name" { type = string }
variable "waf_policy_name" { type = string }
variable "resource_group_name" { type = string }
variable "sku_name" {
  type    = string
  default = "Premium_AzureFrontDoor"
}
variable "mode" {
  type    = string
  default = "Prevention"
}
variable "tags" { type = map(string) }
