# modules/keyvault/outputs.tf
# Key Vault module outputs

output "keyvault_id" {
  description = "ID of the Key Vault"
  value       = azurerm_key_vault.main.id
}

output "keyvault_name" {
  description = "Name of the Key Vault"
  value       = azurerm_key_vault.main.name
}

output "keyvault_uri" {
  description = "URI of the Key Vault"
  value       = azurerm_key_vault.main.vault_uri
}

output "postgres_connection_string_secret_id" {
  description = "ID of the PostgreSQL connection string secret"
  value       = azurerm_key_vault_secret.postgres_connection_string.id
}

output "redis_connection_string_secret_id" {
  description = "ID of the Redis connection string secret"
  value       = azurerm_key_vault_secret.redis_connection_string.id
}

output "redis_primary_key_secret_id" {
  description = "ID of the Redis primary key secret"
  value       = azurerm_key_vault_secret.redis_primary_key.id
}