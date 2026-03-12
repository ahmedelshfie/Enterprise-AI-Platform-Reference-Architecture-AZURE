output "dr_resource_group" { value = module.dr_region.resource_group_name }
output "dr_spoke_vnet_id" { value = module.dr_spoke.vnet_id }
output "dr_aks_id" { value = module.dr_aks.id }
