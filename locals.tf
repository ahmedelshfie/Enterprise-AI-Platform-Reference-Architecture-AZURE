locals {
  name_prefix = lower(replace("${var.project_name}-${var.environment}", " ", "-"))
}