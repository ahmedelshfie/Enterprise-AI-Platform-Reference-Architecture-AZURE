resource "azurerm_kubernetes_cluster" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = var.dns_prefix
  kubernetes_version  = var.kubernetes_version
  sku_tier            = var.sku_tier
  tags                = var.tags

  # Security: Enable private cluster for production environments
  private_cluster_enabled = var.private_cluster_enabled

  # Security: Disable local accounts to enforce RBAC
  local_account_disabled = var.local_account_disabled

  # Cost: Use auto-scaling for optimal resource utilization
  default_node_pool {
    name                         = "system"
    node_count                   = var.node_count
    min_count                    = var.node_pool_min_count
    max_count                    = var.node_pool_max_count
    enable_auto_scaling          = var.enable_auto_scaling
    vm_size                      = var.vm_size
    vnet_subnet_id               = var.subnet_id
    os_disk_size_gb              = var.os_disk_size_gb
    os_sku                       = var.os_sku
    zones                        = var.availability_zones
    only_critical_addons_enabled = true
    upgrade_settings {
      max_surge = "10%"
    }
  }

  # Security: Use managed identity with workload identity federation
  identity {
    type = "SystemAssigned"
  }

  # Security: Enable OIDC issuer for workload identity
  oidc_issuer_enabled       = var.oidc_issuer_enabled
  workload_identity_enabled = var.workload_identity_enabled

  # Security: Enable Azure Defender for Kubernetes
  microsoft_defender_enabled = var.microsoft_defender_enabled

  # Security: Enable Azure Policy add-on
  azure_policy_enabled = var.azure_policy_enabled

  # Compliance: Enable RBAC authorization
  role_based_access_control_enabled = true

  # Security: Network isolation
  network_profile {
    network_plugin      = "azure"
    network_policy      = "azure"
    dns_service_ip      = var.dns_service_ip
    service_cidr        = var.service_cidr
    load_balancer_sku   = "standard"
    outbound_type       = var.outbound_type
    ebpf_data_plane     = var.ebpf_data_plane
    ip_versions         = ["IPv4"]
    pod_cidr            = var.pod_cidr
    network_plugin_mode = var.network_plugin_mode
  }

  # Observability: Enhanced monitoring
  oms_agent {
    log_analytics_workspace_id = var.log_analytics_workspace_id
  }

  # Security: Enable Kubernetes Audit Logs
  monitor_metrics {
    annotations_allowed = var.monitor_annotations_allowed
    labels_allowed      = var.monitor_labels_allowed
  }

  # Maintenance: Auto-upgrade channel for security patches
  automatic_upgrade_channel = var.automatic_upgrade_channel

  # Cost: Use spot instances for non-critical workloads (optional)
  # spot_max_price = var.spot_max_price

  lifecycle {
    ignore_changes = [
      # Allow node pool to scale independently
      default_node_pool[0].node_count,
    ]
  }
}

