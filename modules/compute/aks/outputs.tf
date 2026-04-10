output "id" {
  value       = azurerm_kubernetes_cluster.this.id
  description = "The ID of the AKS cluster"
}

output "name" {
  value       = azurerm_kubernetes_cluster.this.name
  description = "The name of the AKS cluster"
}

output "kube_config_raw" {
  value       = azurerm_kubernetes_cluster.this.kube_config_raw
  description = "Raw Kubernetes config for authentication (sensitive)"
  sensitive   = true
}

output "kubelet_identity_object_id" {
  value       = azurerm_kubernetes_cluster.this.kubelet_identity[0].object_id
  description = "Object ID of the kubelet managed identity"
}

output "identity_principal_id" {
  value       = azurerm_kubernetes_cluster.this.identity[0].principal_id
  description = "Principal ID of the cluster managed identity"
}

output "oidc_issuer_url" {
  value       = azurerm_kubernetes_cluster.this.oidc_issuer_url
  description = "OIDC issuer URL for workload identity federation"
}

output "private_fqdn" {
  value       = azurerm_kubernetes_cluster.this.private_fqdn
  description = "Private FQDN of the AKS cluster (for private clusters)"
}

output "fqdn" {
  value       = azurerm_kubernetes_cluster.this.fqdn
  description = "Public FQDN of the AKS cluster"
}

output "node_resource_group" {
  value       = azurerm_kubernetes_cluster.this.node_resource_group
  description = "Auto-generated resource group for AKS nodes"
}

output "portal_link" {
  value       = azurerm_kubernetes_cluster.this.portal_link
  description = "Direct link to the AKS cluster in Azure Portal"
}
