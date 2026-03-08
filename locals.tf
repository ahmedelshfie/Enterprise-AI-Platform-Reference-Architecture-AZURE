locals {
  name_prefix = lower(replace("${var.project_name}-${var.environment}", " ", "-"))

  common_tags = merge(var.tags, {
    environment = var.environment
    project     = var.project_name
  })
}
