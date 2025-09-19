# modules/labelstudio/variables.tf
# Label Studio Enterprise module variables

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "aks_cluster_name" {
  description = "Name of the AKS cluster where Label Studio will be deployed"
  type        = string
}

variable "release_name" {
  description = "Helm release name for Label Studio Enterprise"
  type        = string
  default     = "label-studio"
}

variable "namespace" {
  description = "Kubernetes namespace for Label Studio Enterprise"
  type        = string
  default     = "label-studio"
}

variable "chart_version" {
  description = "Version of the Label Studio Enterprise Helm chart"
  type        = string
  default     = "1.4.3"
}

variable "image_tag" {
  description = "Docker image tag for Label Studio Enterprise"
  type        = string
  default     = "latest"
}

# =============================================================================
# LABEL STUDIO CONFIGURATION
# =============================================================================

variable "ingress_enabled" {
  description = "Enable ingress for Label Studio"
  type        = bool
  default     = true
}

variable "ingress_host" {
  description = "Hostname for Label Studio ingress"
  type        = string
  default     = "labelstudio.local"
}

variable "ingress_path" {
  description = "Path for Label Studio ingress"
  type        = string
  default     = "/"
}

variable "ingress_annotations" {
  description = "Annotations for the ingress resource"
  type        = map(string)
  default = {
    "kubernetes.io/ingress.class"                = "nginx"
    "nginx.ingress.kubernetes.io/rewrite-target" = "/"
    "nginx.ingress.kubernetes.io/ssl-redirect"   = "false"
  }
}

variable "enable_tls" {
  description = "Enable TLS for Label Studio ingress"
  type        = bool
  default     = false
}

variable "tls_secret_name" {
  description = "Name of the TLS secret for ingress"
  type        = string
  default     = "labelstudio-tls"
}

# =============================================================================
# APPLICATION RESOURCES
# =============================================================================

variable "app_replicas" {
  description = "Number of replicas for the Label Studio app"
  type        = number
  default     = 1
}

variable "app_resources" {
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

# =============================================================================
# RQ WORKER CONFIGURATION
# =============================================================================

variable "rqworker_queues" {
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

variable "rqworker_resources" {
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

# =============================================================================
# DATABASE CONFIGURATION
# =============================================================================

variable "postgres_host" {
  description = "PostgreSQL host for Label Studio"
  type        = string
}

variable "postgres_port" {
  description = "PostgreSQL port"
  type        = number
  default     = 5432
}

variable "postgres_database" {
  description = "PostgreSQL database name"
  type        = string
  default     = "labeldb"
}

variable "postgres_username" {
  description = "PostgreSQL username"
  type        = string
  default     = "psqladmin"
}

variable "postgres_password" {
  description = "PostgreSQL password"
  type        = string
  sensitive   = true
}

variable "postgres_ssl_mode" {
  description = "PostgreSQL SSL mode"
  type        = string
  default     = "require"
}

# =============================================================================
# REDIS CONFIGURATION
# =============================================================================

variable "redis_host" {
  description = "Redis host for Label Studio"
  type        = string
}

variable "redis_port" {
  description = "Redis port"
  type        = number
  default     = 6380
}

variable "redis_password" {
  description = "Redis password"
  type        = string
  sensitive   = true
}

variable "redis_database" {
  description = "Redis database number"
  type        = number
  default     = 0
}

variable "redis_ssl_enabled" {
  description = "Enable SSL for Redis connection"
  type        = bool
  default     = true
}

# =============================================================================
# ENTERPRISE LICENSE
# =============================================================================

variable "enterprise_license" {
  description = "Label Studio Enterprise license key or URL"
  type        = string
  sensitive   = true
}

variable "docker_registry_username" {
  description = "Docker registry username for Label Studio Enterprise images"
  type        = string
  default     = "heartexlabs"
}

variable "docker_registry_password" {
  description = "Docker registry password for Label Studio Enterprise images"
  type        = string
  sensitive   = true
}

# =============================================================================
# SECURITY CONFIGURATION
# =============================================================================

variable "ssrf_protection_enabled" {
  description = "Enable SSRF protection for production environments"
  type        = bool
  default     = true
}

variable "extra_environment_vars" {
  description = "Extra environment variables for Label Studio"
  type        = map(string)
  default     = {}
}

variable "extra_environment_secrets" {
  description = "Extra environment secrets for Label Studio"
  type        = map(string)
  default     = {}
}

# =============================================================================
# STORAGE CONFIGURATION
# =============================================================================

variable "storage_persistence_enabled" {
  description = "Enable persistent storage for Label Studio"
  type        = bool
  default     = true
}

variable "storage_size" {
  description = "Size of persistent storage"
  type        = string
  default     = "10Gi"
}

variable "storage_class" {
  description = "Storage class for persistent volumes"
  type        = string
  default     = "default"
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}