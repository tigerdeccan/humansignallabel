# main.tf
# Main Terraform configuration using modules for AKS, PostgreSQL Flexible Server, and Redis Cache

# =============================================================================
# DATA SOURCES
# =============================================================================

data "azurerm_client_config" "current" {}

# =============================================================================
# RESOURCE GROUP
# =============================================================================

resource "azurerm_resource_group" "main" {
  name     = local.resource_group_name
  location = var.location
  tags     = local.common_tags
}

# =============================================================================
# NETWORKING MODULE
# =============================================================================

module "networking" {
  source = "./modules/networking"

  resource_group_name              = azurerm_resource_group.main.name
  location                        = azurerm_resource_group.main.location
  vnet_name                       = local.vnet_name
  vnet_address_space              = var.vnet_address_space
  aks_subnet_name                 = var.aks_subnet_name
  aks_subnet_address_prefixes     = var.aks_subnet_address_prefixes
  postgres_subnet_name            = var.postgres_subnet_name
  postgres_subnet_address_prefixes = var.postgres_subnet_address_prefixes
  postgres_server_name            = local.postgres_server_name
  tags                           = local.common_tags
}

# =============================================================================
# AKS MODULE
# =============================================================================

module "aks" {
  source = "./modules/aks"

  resource_group_name   = azurerm_resource_group.main.name
  location             = azurerm_resource_group.main.location
  cluster_name         = local.aks_cluster_name
  kubernetes_version   = var.aks_kubernetes_version
  node_count          = var.aks_node_count
  node_vm_size        = var.aks_node_vm_size
  enable_auto_scaling = var.aks_enable_auto_scaling
  min_count           = var.aks_min_count
  max_count           = var.aks_max_count
  network_plugin      = var.aks_network_plugin
  network_policy      = var.aks_network_policy
  subnet_id           = module.networking.aks_subnet_id
  vnet_id             = module.networking.virtual_network_id
  tags                = local.common_tags

  depends_on = [module.networking]
}

# =============================================================================
# POSTGRESQL MODULE
# =============================================================================

module "postgresql" {
  source = "./modules/postgresql"

  resource_group_name            = azurerm_resource_group.main.name
  location                      = azurerm_resource_group.main.location
  server_name                   = local.postgres_server_name
  administrator_login           = var.postgres_administrator_login
  administrator_password        = var.postgres_administrator_password
  sku_name                     = var.postgres_sku_name
  postgresversion              = var.postgres_version
  storage_mb                   = var.postgres_storage_mb
  backup_retention_days        = var.postgres_backup_retention_days
  geo_redundant_backup_enabled = var.postgres_geo_redundant_backup_enabled
  high_availability_enabled    = var.postgres_high_availability_enabled
  database_name                = var.postgres_database_name
  delegated_subnet_id          = module.networking.postgres_subnet_id
  private_dns_zone_id          = module.networking.postgres_private_dns_zone_id
  tags                         = local.common_tags

  depends_on = [module.networking]
}

# =============================================================================
# REDIS MODULE
# =============================================================================

module "redis" {
  source = "./modules/redis"

  resource_group_name   = azurerm_resource_group.main.name
  location             = azurerm_resource_group.main.location
  cache_name           = local.redis_cache_name
  capacity             = var.redis_capacity
  family               = var.redis_family
  sku_name             = var.redis_sku_name
  non_ssl_port_enabled  = var.redis_non_ssl_port_enabled
  minimum_tls_version  = var.redis_minimum_tls_version
  tags                 = local.common_tags
}

# =============================================================================
# KEY VAULT MODULE
# =============================================================================

module "keyvault" {
  source = "./modules/keyvault"

  resource_group_name              = azurerm_resource_group.main.name
  location                        = azurerm_resource_group.main.location
  keyvault_name                   = "mumtazki7717kv"
  tenant_id                       = data.azurerm_client_config.current.tenant_id
  current_user_object_id          = data.azurerm_client_config.current.object_id
  aks_kubelet_identity_object_id  = module.aks.kubelet_identity_object_id
  postgres_connection_string      = module.postgresql.connection_string
  redis_connection_string         = module.redis.connection_string
  redis_primary_key              = module.redis.primary_access_key
  tags                           = local.common_tags

  depends_on = [module.aks, module.postgresql, module.redis]
}

# =============================================================================
# LABEL STUDIO ENTERPRISE MODULE
# =============================================================================

module "labelstudio" {
  source = "./modules/labelstudio"
  
  count = var.deploy_labelstudio ? 1 : 0

  resource_group_name = azurerm_resource_group.main.name
  location           = azurerm_resource_group.main.location
  aks_cluster_name   = module.aks.cluster_name

  # Release configuration
  release_name  = var.labelstudio_release_name
  namespace     = var.labelstudio_namespace
  chart_version = var.labelstudio_chart_version
  image_tag     = var.labelstudio_image_tag

  # Ingress configuration
  ingress_enabled     = var.labelstudio_ingress_enabled
  ingress_host        = var.labelstudio_ingress_host
  ingress_path        = var.labelstudio_ingress_path
  ingress_annotations = var.labelstudio_ingress_annotations
  enable_tls          = var.labelstudio_enable_tls
  tls_secret_name     = var.labelstudio_tls_secret_name

  # Application scaling
  app_replicas      = var.labelstudio_app_replicas
  app_resources     = var.labelstudio_app_resources
  rqworker_queues   = var.labelstudio_rqworker_queues
  rqworker_resources = var.labelstudio_rqworker_resources

  # Database configuration
  postgres_host     = module.postgresql.server_fqdn
  postgres_port     = 5432
  postgres_database = module.postgresql.database_name
  postgres_username = module.postgresql.administrator_login
  postgres_password = var.postgres_administrator_password
  postgres_ssl_mode = var.labelstudio_postgres_ssl_mode

  # Redis configuration
  redis_host        = module.redis.hostname
  redis_port        = module.redis.ssl_port
  redis_password    = module.redis.primary_access_key
  redis_database    = var.labelstudio_redis_database
  redis_ssl_enabled = var.labelstudio_redis_ssl_enabled

  # Enterprise license and registry
  enterprise_license        = var.labelstudio_enterprise_license
  docker_registry_username  = var.labelstudio_docker_registry_username
  docker_registry_password  = var.labelstudio_docker_registry_password

  # Security configuration
  ssrf_protection_enabled  = var.labelstudio_ssrf_protection_enabled
  extra_environment_vars   = var.labelstudio_extra_environment_vars
  extra_environment_secrets = var.labelstudio_extra_environment_secrets

  # Storage configuration
  storage_persistence_enabled = var.labelstudio_storage_persistence_enabled
  storage_size                = var.labelstudio_storage_size
  storage_class               = var.labelstudio_storage_class

  tags = local.common_tags

  depends_on = [module.aks, module.postgresql, module.redis, module.keyvault]
}



