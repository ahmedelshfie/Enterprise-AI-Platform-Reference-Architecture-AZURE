variable "subscription_id" {
  type = string
}

variable "project_name" {
  type    = string
  default = "enterprise-ai"
}

variable "dr_location" {
  type    = string
  default = "Brazil South"
}

variable "primary_hub_vnet_id" {
  type = string
}

variable "log_analytics_workspace_id" {
  type = string
}

variable "tags" {
  type = map(string)
  default = {
    owner = "platform-team"
  }
}