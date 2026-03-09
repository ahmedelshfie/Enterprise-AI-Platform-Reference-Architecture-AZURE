variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "tags" {
  type = map(string)
}

variable "project_name" {
  type    = string
  default = "enterprise-ai"
}