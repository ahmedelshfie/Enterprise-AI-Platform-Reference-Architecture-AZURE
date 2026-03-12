variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "tenant_id" {
  type = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "production"
}

variable "project_name" {
  type    = string
  default = "enterprise-ai"
}

variable "primary_location" {
  type    = string
  default = "East US"
}

variable "dr_location" {
  type    = string
  default = "Brazil South"
}

variable "sql_admin_login" {
  type = string
}

variable "sql_admin_password" {
  type      = string
  sensitive = true
}

variable "tags" {
  type = map(string)
  default = {
    cost_center = "platform"
    owner       = "cloud-team"
  }
}