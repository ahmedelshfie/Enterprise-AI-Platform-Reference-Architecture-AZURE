variable "name" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "dns_prefix" { type = string }
variable "kubernetes_version" {
  type    = string
  default = "1.30.0"
}
variable "sku_tier" {
  type    = string
  default = "Standard"
}
variable "node_count" {
  type    = number
  default = 3
}
variable "vm_size" {
  type    = string
  default = "Standard_D4ds_v5"
}
variable "subnet_id" { type = string }
variable "dns_service_ip" {
  type    = string
  default = "10.2.0.10"
}
variable "service_cidr" {
  type    = string
  default = "10.2.0.0/24"
}
variable "log_analytics_workspace_id" { type = string }
variable "tags" { type = map(string) }
