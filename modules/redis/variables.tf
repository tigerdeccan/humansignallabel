# modules/redis/variables.tf
# Redis module variables

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "cache_name" {
  description = "Name of the Redis Cache"
  type        = string
}

variable "capacity" {
  description = "Redis cache capacity"
  type        = number
  default     = 1
}

variable "family" {
  description = "Redis cache family (C for Basic/Standard, P for Premium)"
  type        = string
  default     = "C"
}

variable "sku_name" {
  description = "Redis cache SKU name (Basic, Standard, Premium)"
  type        = string
  default     = "Standard"
}

variable "non_ssl_port_enabled" {
  description = "Enable non-SSL port for Redis"
  type        = bool
  default     = false
}

variable "minimum_tls_version" {
  description = "Minimum TLS version for Redis"
  type        = string
  default     = "1.2"
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}