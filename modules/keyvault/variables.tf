# modules/keyvault/variables.tf
# Key Vault module variables

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "keyvault_name" {
  description = "Name of the Key Vault"
  type        = string
}

variable "tenant_id" {
  description = "Azure AD tenant ID"
  type        = string
}

variable "current_user_object_id" {
  description = "Object ID of the current user for Key Vault access"
  type        = string
}

variable "aks_kubelet_identity_object_id" {
  description = "Object ID of the AKS kubelet identity for Key Vault access"
  type        = string
}

variable "postgres_connection_string" {
  description = "PostgreSQL connection string to store in Key Vault"
  type        = string
  sensitive   = true
}

variable "redis_connection_string" {
  description = "Redis connection string to store in Key Vault"
  type        = string
}

variable "redis_primary_key" {
  description = "Redis primary access key to store in Key Vault"
  type        = string
  sensitive   = true
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}