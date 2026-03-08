output "openai_id" { value = azurerm_cognitive_account.openai.id }
output "ml_workspace_id" { value = azurerm_machine_learning_workspace.this.id }
output "model_storage_id" { value = azurerm_storage_account.model.id }
