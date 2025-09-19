# modules/redis/main.tf
# Redis module - Cache configuration

# =============================================================================
# REDIS CACHE
# =============================================================================

resource "azurerm_redis_cache" "main" {
  name                = var.cache_name
  location            = var.location
  resource_group_name = var.resource_group_name
  capacity            = var.capacity
  family              = var.family
  sku_name            = var.sku_name
  non_ssl_port_enabled = var.non_ssl_port_enabled
  minimum_tls_version = var.minimum_tls_version

  redis_configuration {
    authentication_enabled = true
  }

  tags = var.tags
}