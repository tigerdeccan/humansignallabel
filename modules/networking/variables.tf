# modules/networking/variables.tf
# Networking module variables

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "vnet_name" {
  description = "Name of the virtual network"
  type        = string
}

variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "aks_subnet_name" {
  description = "Name of the AKS subnet"
  type        = string
  default     = "aks-subnet"
}

variable "aks_subnet_address_prefixes" {
  description = "Address prefixes for AKS subnet"
  type        = list(string)
  default     = ["10.0.1.0/24"]
}

variable "postgres_subnet_name" {
  description = "Name of the PostgreSQL subnet"
  type        = string
  default     = "postgres-subnet"
}

variable "postgres_subnet_address_prefixes" {
  description = "Address prefixes for PostgreSQL subnet"
  type        = list(string)
  default     = ["10.0.2.0/24"]
}

variable "postgres_server_name" {
  description = "Name of the PostgreSQL server for private DNS zone"
  type        = string
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}