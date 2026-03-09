variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "enable_delete_lock" {
  type    = bool
  default = false
}
variable "tags" { type = map(string) }
variable "enable_delete_lock" {
  type    = bool
  default = false
}
