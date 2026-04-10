variable "name" {
  type        = string
  description = "Name of the AKS cluster"
}

variable "location" {
  type        = string
  description = "Azure region for the AKS cluster"
}

variable "resource_group_name" {
  type        = string
  description = "Resource group name"
}

variable "dns_prefix" {
  type        = string
  description = "DNS prefix for the AKS cluster"
}

variable "kubernetes_version" {
  type        = string
  default     = "1.30.0"
  description = "Kubernetes version to deploy"
}

variable "sku_tier" {
  type        = string
  default     = "Standard"
  description = "SKU tier: Standard or Free"
}

variable "node_count" {
  type        = number
  default     = 3
  description = "Initial number of nodes in the system pool"
}

variable "node_pool_min_count" {
  type        = number
  default     = 1
  description = "Minimum number of nodes for auto-scaling (cost optimization)"
}

variable "node_pool_max_count" {
  type        = number
  default     = 10
  description = "Maximum number of nodes for auto-scaling"
}

variable "enable_auto_scaling" {
  type        = bool
  default     = true
  description = "Enable cluster autoscaler for cost optimization"
}

variable "vm_size" {
  type        = string
  default     = "Standard_D4ds_v5"
  description = "VM size for node pool"
}

variable "os_disk_size_gb" {
  type        = number
  default     = 128
  description = "OS disk size in GB"
}

variable "os_sku" {
  type        = string
  default     = "Ubuntu"
  description = "OS SKU for nodes (Ubuntu, AzureLinux, Windows2019, Windows2022)"
}

variable "availability_zones" {
  type        = list(string)
  default     = ["1", "2", "3"]
  description = "Availability zones for high availability"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID for AKS deployment"
}

variable "dns_service_ip" {
  type        = string
  default     = "10.2.0.10"
  description = "DNS service IP address"
}

variable "service_cidr" {
  type        = string
  default     = "10.2.0.0/24"
  description = "Service CIDR range"
}

variable "pod_cidr" {
  type        = string
  default     = "10.244.0.0/16"
  description = "Pod CIDR range"
}

variable "network_plugin_mode" {
  type        = string
  default     = ""
  description = "Network plugin mode (e.g., 'overlay' for Kubenet)"
}

variable "outbound_type" {
  type        = string
  default     = "loadBalancer"
  description = "Outbound type: loadBalancer, userDefinedRouting, managedNATGateway, userAssignedNATGateway"
}

variable "ebpf_data_plane" {
  type        = string
  default     = ""
  description = "eBPF data plane: cilium or empty for default"
}

variable "log_analytics_workspace_id" {
  type        = string
  description = "Log Analytics workspace ID for monitoring"
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to resources"
}

# Security variables
variable "private_cluster_enabled" {
  type        = bool
  default     = false
  description = "Enable private cluster (recommended for production)"
}

variable "local_account_disabled" {
  type        = bool
  default     = true
  description = "Disable local accounts to enforce RBAC"
}

variable "oidc_issuer_enabled" {
  type        = bool
  default     = true
  description = "Enable OIDC issuer for workload identity federation"
}

variable "workload_identity_enabled" {
  type        = bool
  default     = true
  description = "Enable workload identity for pod authentication"
}

variable "microsoft_defender_enabled" {
  type        = bool
  default     = true
  description = "Enable Microsoft Defender for Kubernetes"
}

variable "azure_policy_enabled" {
  type        = bool
  default     = true
  description = "Enable Azure Policy add-on for governance"
}

variable "monitor_annotations_allowed" {
  type        = list(string)
  default     = []
  description = "Allowed annotations for monitor metrics"
}

variable "monitor_labels_allowed" {
  type        = list(string)
  default     = []
  description = "Allowed labels for monitor metrics"
}

variable "automatic_upgrade_channel" {
  type        = string
  default     = "stable"
  description = "Auto-upgrade channel: none, patch, stable, rapid, node-image"
}
