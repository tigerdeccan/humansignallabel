# outputs.tf
# Output values for the modularized Terraform configuration

# =============================================================================
# RESOURCE GROUP OUTPUTS
# =============================================================================

output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.main.name
}

output "resource_group_location" {
  description = "Location of the resource group"
  value       = azurerm_resource_group.main.location
}

output "resource_group_id" {
  description = "ID of the resource group"
  value       = azurerm_resource_group.main.id
}

# =============================================================================
# NETWORKING MODULE OUTPUTS
# =============================================================================

output "virtual_network_name" {
  description = "Name of the virtual network"
  value       = module.networking.virtual_network_name
}

output "virtual_network_id" {
  description = "ID of the virtual network"
  value       = module.networking.virtual_network_id
}

output "aks_subnet_id" {
  description = "ID of the AKS subnet"
  value       = module.networking.aks_subnet_id
}

output "postgres_subnet_id" {
  description = "ID of the PostgreSQL subnet"
  value       = module.networking.postgres_subnet_id
}

output "postgres_private_dns_zone_id" {
  description = "ID of the PostgreSQL private DNS zone"
  value       = module.networking.postgres_private_dns_zone_id
}

# =============================================================================
# AKS MODULE OUTPUTS
# =============================================================================

output "aks_cluster_name" {
  description = "Name of the AKS cluster"
  value       = module.aks.cluster_name
}

output "aks_cluster_id" {
  description = "ID of the AKS cluster"
  value       = module.aks.cluster_id
}

output "aks_cluster_fqdn" {
  description = "FQDN of the AKS cluster"
  value       = module.aks.cluster_fqdn
}

output "aks_cluster_kubernetes_version" {
  description = "Kubernetes version of the AKS cluster"
  value       = module.aks.kubernetes_version
}

output "aks_cluster_node_resource_group" {
  description = "Resource group name of the AKS cluster nodes"
  value       = module.aks.node_resource_group
}

output "aks_cluster_identity_principal_id" {
  description = "Principal ID of the system assigned identity of the AKS cluster"
  value       = module.aks.identity_principal_id
}

output "aks_kubelet_identity_object_id" {
  description = "Object ID of the kubelet identity"
  value       = module.aks.kubelet_identity_object_id
}

output "aks_kubelet_identity_client_id" {
  description = "Client ID of the kubelet identity"
  value       = module.aks.kubelet_identity_client_id
}

# Sensitive output for kubeconfig
output "aks_kube_config" {
  description = "Kubeconfig for the AKS cluster"
  value       = module.aks.kube_config
  sensitive   = true
}

output "log_analytics_workspace_name" {
  description = "Name of the Log Analytics Workspace"
  value       = module.aks.log_analytics_workspace_name
}

output "log_analytics_workspace_id" {
  description = "ID of the Log Analytics Workspace"
  value       = module.aks.log_analytics_workspace_id
}

output "log_analytics_workspace_primary_shared_key" {
  description = "Primary shared key of the Log Analytics Workspace"
  value       = module.aks.log_analytics_workspace_primary_shared_key
  sensitive   = true
}

# =============================================================================
# POSTGRESQL MODULE OUTPUTS
# =============================================================================

output "postgres_server_name" {
  description = "Name of the PostgreSQL Flexible Server"
  value       = module.postgresql.server_name
}

output "postgres_server_id" {
  description = "ID of the PostgreSQL Flexible Server"
  value       = module.postgresql.server_id
}

output "postgres_server_fqdn" {
  description = "FQDN of the PostgreSQL Flexible Server"
  value       = module.postgresql.server_fqdn
}

output "postgres_database_name" {
  description = "Name of the PostgreSQL database"
  value       = module.postgresql.database_name
}

output "postgres_administrator_login" {
  description = "Administrator login for PostgreSQL server"
  value       = module.postgresql.administrator_login
}

# Connection string (marked as sensitive)
output "postgres_connection_string" {
  description = "PostgreSQL connection string"
  value       = module.postgresql.connection_string
  sensitive   = true
}

# =============================================================================
# REDIS MODULE OUTPUTS
# =============================================================================

output "redis_cache_name" {
  description = "Name of the Redis Cache"
  value       = module.redis.cache_name
}

output "redis_cache_id" {
  description = "ID of the Redis Cache"
  value       = module.redis.cache_id
}

output "redis_cache_hostname" {
  description = "Hostname of the Redis Cache"
  value       = module.redis.hostname
}

output "redis_cache_ssl_port" {
  description = "SSL port of the Redis Cache"
  value       = module.redis.ssl_port
}

output "redis_cache_port" {
  description = "Non-SSL port of the Redis Cache"
  value       = module.redis.port
}

# Sensitive outputs for Redis
output "redis_primary_access_key" {
  description = "Primary access key for Redis Cache"
  value       = module.redis.primary_access_key
  sensitive   = true
}

output "redis_secondary_access_key" {
  description = "Secondary access key for Redis Cache"
  value       = module.redis.secondary_access_key
  sensitive   = true
}

output "redis_connection_string" {
  description = "Redis connection string"
  value       = module.redis.connection_string
}

output "redis_connection_string_with_key" {
  description = "Redis connection string with access key"
  value       = module.redis.connection_string_with_key
  sensitive   = true
}

# =============================================================================
# KEY VAULT MODULE OUTPUTS
# =============================================================================

output "key_vault_name" {
  description = "Name of the Key Vault"
  value       = module.keyvault.keyvault_name
}

output "key_vault_id" {
  description = "ID of the Key Vault"
  value       = module.keyvault.keyvault_id
}

output "key_vault_uri" {
  description = "URI of the Key Vault"
  value       = module.keyvault.keyvault_uri
}

# =============================================================================
# SUMMARY OUTPUTS
# =============================================================================

output "deployment_summary" {
  description = "Summary of deployed resources with naming convention"
  value = {
    resource_group_name    = azurerm_resource_group.main.name
    aks_cluster_name      = module.aks.cluster_name
    postgres_server_name  = module.postgresql.server_name
    redis_cache_name      = module.redis.cache_name
    key_vault_name        = module.keyvault.keyvault_name
    virtual_network_name  = module.networking.virtual_network_name
    environment           = var.environment
    project_name          = var.project_name
    company_prefix        = var.company_prefix
    location              = var.location
  }
}

# =============================================================================
# KUBERNETES CLUSTER COMMANDS
# =============================================================================

output "kubectl_commands" {
  description = "Useful kubectl commands for connecting to the cluster"
  value = {
    get_credentials = "az aks get-credentials --resource-group ${azurerm_resource_group.main.name} --name ${module.aks.cluster_name}"
    cluster_info    = "kubectl cluster-info"
    get_nodes       = "kubectl get nodes"
    get_pods        = "kubectl get pods --all-namespaces"
  }
}

# =============================================================================
# LABEL STUDIO ENTERPRISE OUTPUTS
# =============================================================================
