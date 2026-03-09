variable "name" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "os_type" {
  type    = string
  default = "Linux"
}
variable "sku_name" {
  type    = string
  default = "P1v3"
}
variable "app_settings" {
  type    = map(string)
  default = {}
}
variable "tags" { type = map(string) }
