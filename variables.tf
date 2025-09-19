# variables.tf
# Terraform configuration for AKS, PostgreSQL Flexible Server, and Redis Cache

# =============================================================================
# NAMING STANDARDS VARIABLES
# =============================================================================

variable "project_name" {
  description = "Name of the project for resource naming"
  type        = string
  default     = "labeltool"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
  
  validation {
    condition     = contains(["dev", "test", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, test, staging, prod."
  }
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "East US"
}

variable "company_prefix" {
  description = "Company prefix for resource naming"
  type        = string
  default     = "comp"
}

variable "naming_separator" {
  description = "Separator character for resource names"
  type        = string
  default     = "-"
}

# =============================================================================
# RESOURCE GROUP VARIABLES
# =============================================================================

variable "resource_group_name" {
  description = "Name of the resource group (will use naming convention if not specified)"
  type        = string
  default     = ""
}

# =============================================================================
# AKS CLUSTER VARIABLES
# =============================================================================

variable "aks_cluster_name" {
  description = "Name of the AKS cluster (will use naming convention if not specified)"
  type        = string
  default     = ""
}

variable "aks_node_count" {
  description = "Number of nodes in the AKS cluster"
  type        = number
  default     = 2
  
  validation {
    condition     = var.aks_node_count >= 1 && var.aks_node_count <= 100
    error_message = "AKS node count must be between 1 and 100."
  }
}

variable "aks_node_vm_size" {
  description = "VM size for AKS nodes"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "aks_kubernetes_version" {
  description = "Kubernetes version for AKS cluster"
  type        = string
  default     = "1.28.9"
}

variable "aks_enable_auto_scaling" {
  description = "Enable auto scaling for AKS node pool"
  type        = bool
  default     = true
}

variable "aks_min_count" {
  description = "Minimum number of nodes when auto scaling is enabled"
  type        = number
  default     = 1
}

variable "aks_max_count" {
  description = "Maximum number of nodes when auto scaling is enabled"
  type        = number
  default     = 5
}

variable "aks_network_plugin" {
  description = "Network plugin for AKS (azure or kubenet)"
  type        = string
  default     = "azure"
}

variable "aks_network_policy" {
  description = "Network policy for AKS"
  type        = string
  default     = "azure"
}

# =============================================================================
# POSTGRESQL FLEXIBLE SERVER VARIABLES
# =============================================================================

variable "postgres_server_name" {
  description = "Name of the PostgreSQL Flexible Server (will use naming convention if not specified)"
  type        = string
  default     = ""
}

variable "postgres_administrator_login" {
  description = "Administrator login for PostgreSQL server"
  type        = string
  default     = "psqladmin"
}

variable "postgres_administrator_password" {
  description = "Administrator password for PostgreSQL server"
  type        = string
  sensitive   = true
}

variable "postgres_sku_name" {
  description = "SKU name for PostgreSQL Flexible Server"
  type        = string
  default     = "GP_Standard_D2s_v3"
}

variable "postgres_version" {
  description = "PostgreSQL version"
  type        = string
  default     = "14"
}

variable "postgres_storage_mb" {
  description = "Storage size in MB for PostgreSQL server"
  type        = number
  default     = 32768
}

variable "postgres_backup_retention_days" {
  description = "Backup retention period in days"
  type        = number
  default     = 7
}

variable "postgres_geo_redundant_backup_enabled" {
  description = "Enable geo-redundant backup"
  type        = bool
  default     = false
}

variable "postgres_high_availability_enabled" {
  description = "Enable high availability for PostgreSQL"
  type        = bool
  default     = false
}

variable "postgres_database_name" {
  description = "Name of the PostgreSQL database to create"
  type        = string
  default     = "labeldb"
}

# =============================================================================
# REDIS CACHE VARIABLES
# =============================================================================

variable "redis_cache_name" {
  description = "Name of the Redis Cache (will use naming convention if not specified)"
  type        = string
  default     = ""
}

variable "redis_capacity" {
  description = "Redis cache capacity"
  type        = number
  default     = 1
}

variable "redis_family" {
  description = "Redis cache family (C for Basic/Standard, P for Premium)"
  type        = string
  default     = "C"
}

variable "redis_sku_name" {
  description = "Redis cache SKU name (Basic, Standard, Premium)"
  type        = string
  default     = "Standard"
}

variable "redis_non_ssl_port_enabled" {
  description = "Enable non-SSL port for Redis"
  type        = bool
  default     = false
}

variable "redis_minimum_tls_version" {
  description = "Minimum TLS version for Redis"
  type        = string
  default     = "1.2"
}

# =============================================================================
# NETWORK VARIABLES
# =============================================================================

variable "vnet_name" {
  description = "Name of the virtual network (will use naming convention if not specified)"
  type        = string
  default     = ""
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

# =============================================================================
# COMMON TAGS
# =============================================================================

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default = {
    Project     = "labeltool"
    ManagedBy   = "terraform"
    CreatedDate = ""
  }
}

# =============================================================================
# LABEL STUDIO ENTERPRISE VARIABLES
# =============================================================================

variable "deploy_labelstudio" {
  description = "Whether to deploy Label Studio Enterprise"
  type        = bool
  default     = true
}

variable "labelstudio_release_name" {
  description = "Helm release name for Label Studio Enterprise"
  type        = string
  default     = "label-studio"
}

variable "labelstudio_namespace" {
  description = "Kubernetes namespace for Label Studio Enterprise"
  type        = string
  default     = "label-studio"
}

variable "labelstudio_chart_version" {
  description = "Version of the Label Studio Enterprise Helm chart"
  type        = string
  default     = "1.4.3"
}

variable "labelstudio_image_tag" {
  description = "Docker image tag for Label Studio Enterprise"
  type        = string
  default     = "latest"
}

variable "labelstudio_ingress_enabled" {
  description = "Enable ingress for Label Studio"
  type        = bool
  default     = true
}

variable "labelstudio_ingress_host" {
  description = "Hostname for Label Studio ingress"
  type        = string
  default     = "labelstudio.local"
}

variable "labelstudio_ingress_path" {
  description = "Path for Label Studio ingress"
  type        = string
  default     = "/"
}

variable "labelstudio_ingress_annotations" {
  description = "Annotations for the ingress resource"
  type        = map(string)
  default = {
    "kubernetes.io/ingress.class"                = "nginx"
    "nginx.ingress.kubernetes.io/rewrite-target" = "/"
    "nginx.ingress.kubernetes.io/ssl-redirect"   = "false"
  }
}

variable "labelstudio_enable_tls" {
  description = "Enable TLS for Label Studio ingress"
  type        = bool
  default     = false
}

variable "labelstudio_tls_secret_name" {
  description = "Name of the TLS secret for ingress"
  type        = string
  default     = "labelstudio-tls"
}

variable "labelstudio_app_replicas" {
  description = "Number of replicas for the Label Studio app"
  type        = number
  default     = 1
}

variable "labelstudio_app_resources" {
  description = "Resource requests and limits for the Label Studio app"
  type = object({
    requests = object({
      memory = string
      cpu    = string
    })
    limits = object({
      memory = string
      cpu    = string
    })
  })
  default = {
    requests = {
      memory = "1024Mi"
      cpu    = "1000m"
    }
    limits = {
      memory = "6144Mi"
      cpu    = "4000m"
    }
  }
}

variable "labelstudio_rqworker_queues" {
  description = "Configuration for RQ worker queues"
  type = object({
    high = object({
      replicas = number
    })
    low = object({
      replicas = number
    })
    default = object({
      replicas = number
    })
    critical = object({
      replicas = number
    })
  })
  default = {
    high = {
      replicas = 1
    }
    low = {
      replicas = 1
    }
    default = {
      replicas = 4
    }
    critical = {
      replicas = 1
    }
  }
}

variable "labelstudio_rqworker_resources" {
  description = "Resource requests and limits for RQ workers"
  type = object({
    requests = object({
      memory = string
      cpu    = string
    })
    limits = object({
      memory = string
      cpu    = string
    })
  })
  default = {
    requests = {
      memory = "256Mi"
      cpu    = "100m"
    }
    limits = {
      memory = "1024Mi"
      cpu    = "1000m"
    }
  }
}

variable "labelstudio_postgres_ssl_mode" {
  description = "PostgreSQL SSL mode for Label Studio"
  type        = string
  default     = "require"
}

variable "labelstudio_redis_database" {
  description = "Redis database number for Label Studio"
  type        = number
  default     = 0
}

variable "labelstudio_redis_ssl_enabled" {
  description = "Enable SSL for Redis connection in Label Studio"
  type        = bool
  default     = true
}

variable "labelstudio_enterprise_license" {
  description = "Label Studio Enterprise license key or URL"
  type        = string
  sensitive   = true
  default     = ""
}

variable "labelstudio_docker_registry_username" {
  description = "Docker registry username for Label Studio Enterprise images"
  type        = string
  default     = "heartexlabs"
}

variable "labelstudio_docker_registry_password" {
  description = "Docker registry password for Label Studio Enterprise images"
  type        = string
  sensitive   = true
  default     = ""
}

variable "labelstudio_ssrf_protection_enabled" {
  description = "Enable SSRF protection for production environments"
  type        = bool
  default     = true
}

variable "labelstudio_extra_environment_vars" {
  description = "Extra environment variables for Label Studio"
  type        = map(string)
  default     = {}
}

variable "labelstudio_extra_environment_secrets" {
  description = "Extra environment secrets for Label Studio"
  type        = map(string)
  default     = {}
}

variable "labelstudio_storage_persistence_enabled" {
  description = "Enable persistent storage for Label Studio"
  type        = bool
  default     = true
}

variable "labelstudio_storage_size" {
  description = "Size of persistent storage for Label Studio"
  type        = string
  default     = "10Gi"
}

variable "labelstudio_storage_class" {
  description = "Storage class for persistent volumes"
  type        = string
  default     = "default"
}

# =============================================================================
# LOCAL VALUES FOR NAMING CONVENTION
# =============================================================================

locals {
  # Generate resource names using naming convention if not provided
  resource_group_name = var.resource_group_name != "" ? var.resource_group_name : "${var.company_prefix}${var.naming_separator}${var.project_name}${var.naming_separator}${var.environment}${var.naming_separator}rg"
  
  aks_cluster_name = var.aks_cluster_name != "" ? var.aks_cluster_name : "${var.company_prefix}${var.naming_separator}${var.project_name}${var.naming_separator}${var.environment}${var.naming_separator}aks"
  
  postgres_server_name = var.postgres_server_name != "" ? var.postgres_server_name : "${var.company_prefix}${var.naming_separator}${var.project_name}${var.naming_separator}${var.environment}${var.naming_separator}psql"
  
  redis_cache_name = var.redis_cache_name != "" ? var.redis_cache_name : "${var.company_prefix}${var.naming_separator}${var.project_name}${var.naming_separator}${var.environment}${var.naming_separator}redis"
  
  vnet_name = var.vnet_name != "" ? var.vnet_name : "${var.company_prefix}${var.naming_separator}${var.project_name}${var.naming_separator}${var.environment}${var.naming_separator}vnet"
  
  # Combine user-provided tags with generated ones
  common_tags = merge(var.common_tags, {
    Environment = var.environment
    Project     = var.project_name
    CreatedDate = formatdate("YYYY-MM-DD", timestamp())
  })
}