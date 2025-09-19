# modules/keyvault/main.tf
# Key Vault module - Secrets management

# =============================================================================
# KEY VAULT
# =============================================================================

resource "azurerm_key_vault" "main" {
  name                        = var.keyvault_name
  location                    = var.location
  resource_group_name         = var.resource_group_name
  enabled_for_disk_encryption = true
  tenant_id                   = var.tenant_id
  soft_delete_retention_days  = 7
  purge_protection_enabled    = false
  sku_name                    = "standard"

  # Access policy for current user
  access_policy {
    tenant_id = var.tenant_id
    object_id = var.current_user_object_id

    key_permissions = [
      "Get",
    ]

    secret_permissions = [
      "Get",
      "Set",
      "List",
      "Delete",
    ]

    storage_permissions = [
      "Get",
    ]
  }

  # Access policy for AKS
  access_policy {
    tenant_id = var.tenant_id
    object_id = var.aks_kubelet_identity_object_id

    secret_permissions = [
      "Get",
      "List",
    ]
  }

  tags = var.tags
}

# =============================================================================
# KEY VAULT SECRETS
# =============================================================================

# Store PostgreSQL connection string in Key Vault
resource "azurerm_key_vault_secret" "postgres_connection_string" {
  name         = "postgres-connection-string"
  value        = var.postgres_connection_string
  key_vault_id = azurerm_key_vault.main.id
  tags         = var.tags
}

# Store Redis connection string in Key Vault
resource "azurerm_key_vault_secret" "redis_connection_string" {
  name         = "redis-connection-string"
  value        = var.redis_connection_string
  key_vault_id = azurerm_key_vault.main.id
  tags         = var.tags
}

# Store Redis primary access key in Key Vault
resource "azurerm_key_vault_secret" "redis_primary_key" {
  name         = "redis-primary-key"
  value        = var.redis_primary_key
  key_vault_id = azurerm_key_vault.main.id
  tags         = var.tags
}