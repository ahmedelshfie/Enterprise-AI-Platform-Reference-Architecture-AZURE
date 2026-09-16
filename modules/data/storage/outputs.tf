output "id" {
  value       = azurerm_storage_account.this.id
  description = "Resource ID of the storage account"
}

output "name" {
  value       = azurerm_storage_account.this.name
  description = "Name of the storage account"
}

output "primary_blob_endpoint" {
  value       = azurerm_storage_account.this.primary_blob_endpoint
  description = "Primary blob endpoint URL"
  sensitive   = false
}

output "primary_file_endpoint" {
  value       = azurerm_storage_account.this.primary_file_endpoint
  description = "Primary file endpoint URL"
  sensitive   = false
}

output "primary_connection_string" {
  value       = azurerm_storage_account.this.primary_connection_string
  description = "Primary connection string for the storage account"
  sensitive   = true
}

output "secondary_connection_string" {
  value       = azurerm_storage_account.this.secondary_connection_string
  description = "Secondary connection string for the storage account (if GRS/RA-GRS)"
  sensitive   = true
}

output "lock_id" {
  value       = try(azurerm_management_lock.storage_lock[0].id, null)
  description = "Resource lock ID if enabled"
}
