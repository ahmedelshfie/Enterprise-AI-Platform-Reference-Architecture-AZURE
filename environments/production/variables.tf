variable "subscription_id" { type = string }
variable "tenant_id" { type = string }
variable "project_name" { type = string default = "enterprise-ai" }
variable "primary_location" { type = string default = "East US" }
variable "dr_location" { type = string default = "Brazil South" }
variable "sql_admin_login" { type = string }
variable "sql_admin_password" { type = string sensitive = true }
variable "tags" {
  type = map(string)
  default = {
    cost_center = "platform"
    owner       = "cloud-team"
  }
}
variable "project_name" {
  type    = string
  default = "enterprise-ai"
}
