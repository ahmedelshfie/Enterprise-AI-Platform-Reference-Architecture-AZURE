output "hub_vnet_id" { value = module.hub.vnet_id }
output "spoke_vnet_id" { value = module.spoke.vnet_id }
output "aks_id" { value = module.aks.id }
output "app_service_hostname" { value = module.app_service.default_hostname }
output "function_hostname" { value = module.functions.default_hostname }
output "key_vault_uri" { value = module.keyvault.vault_uri }
output "openai_id" { value = module.ai_ml.openai_id }
