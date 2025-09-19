# modules/labelstudio/main.tf
# Label Studio Enterprise module - Helm deployment

# =============================================================================
# DATA SOURCES
# =============================================================================

data "azurerm_kubernetes_cluster" "main" {
  name                = var.aks_cluster_name
  resource_group_name = var.resource_group_name
}

# =============================================================================
# KUBERNETES NAMESPACE
# =============================================================================

resource "kubernetes_namespace" "labelstudio" {
  metadata {
    name = var.namespace
    labels = {
      name        = var.namespace
      application = "labelstudio"
    }
  }
}

# =============================================================================
# KUBERNETES SECRETS
# =============================================================================

# Docker registry secret for pulling Label Studio Enterprise images
resource "kubernetes_secret" "docker_registry" {
  metadata {
    name      = "heartex-pull-key"
    namespace = kubernetes_namespace.labelstudio.metadata[0].name
  }

  type = "kubernetes.io/dockerconfigjson"

  data = {
    ".dockerconfigjson" = jsonencode({
      auths = {
        "https://index.docker.io/v2/" = {
          username = var.docker_registry_username
          password = var.docker_registry_password
          auth     = base64encode("${var.docker_registry_username}:${var.docker_registry_password}")
        }
      }
    })
  }
}

# Enterprise license secret
resource "kubernetes_secret" "enterprise_license" {
  metadata {
    name      = "lse-license"
    namespace = kubernetes_namespace.labelstudio.metadata[0].name
  }

  type = "Opaque"

  data = {
    license = var.enterprise_license
  }
}

# PostgreSQL password secret
resource "kubernetes_secret" "postgresql_password" {
  metadata {
    name      = "postgresql-secret"
    namespace = kubernetes_namespace.labelstudio.metadata[0].name
  }

  type = "Opaque"

  data = {
    postgresql-password = var.postgres_password
  }
}

# Redis password secret
resource "kubernetes_secret" "redis_password" {
  metadata {
    name      = "redis-secret"
    namespace = kubernetes_namespace.labelstudio.metadata[0].name
  }

  type = "Opaque"

  data = {
    redis-password = var.redis_password
  }
}

# =============================================================================
# HELM REPOSITORY
# =============================================================================

resource "helm_release" "labelstudio" {
  name       = var.release_name
  repository = "https://charts.heartex.com/"
  chart      = "label-studio"
  version    = var.chart_version
  namespace  = kubernetes_namespace.labelstudio.metadata[0].name

  # Force resource update
  force_update    = false
  cleanup_on_fail = true
  timeout         = 600

  # Values configuration
  values = [
    yamlencode({
      global = {
        image = {
          repository = "heartexlabs/label-studio-enterprise"
          tag        = var.image_tag
        }

        imagePullSecrets = [
          {
            name = kubernetes_secret.docker_registry.metadata[0].name
          }
        ]

        pgConfig = {
          host     = var.postgres_host
          port     = var.postgres_port
          dbName   = var.postgres_database
          userName = var.postgres_username
          password = {
            secretName = kubernetes_secret.postgresql_password.metadata[0].name
            secretKey  = "postgresql-password"
          }
          ssl = {
            pgSslMode = var.postgres_ssl_mode
          }
        }

        redisConfig = {
          host = var.redis_ssl_enabled ? "rediss://${var.redis_host}:${var.redis_port}/${var.redis_database}" : "redis://${var.redis_host}:${var.redis_port}/${var.redis_database}"
          password = {
            secretName = kubernetes_secret.redis_password.metadata[0].name
            secretKey  = "redis-password"
          }
        }

        extraEnvironmentVars = merge(
          {
            SSRF_PROTECTION_ENABLED = tostring(var.ssrf_protection_enabled)
          },
          var.extra_environment_vars
        )

        extraEnvironmentSecrets = var.extra_environment_secrets
      }

      enterprise = {
        enabled = true
        enterpriseLicense = {
          secretName = kubernetes_secret.enterprise_license.metadata[0].name
          secretKey  = "license"
        }
      }

      app = {
        replicas = var.app_replicas
        
        ingress = {
          enabled = var.ingress_enabled
          host    = var.ingress_host
          path    = var.ingress_path
          annotations = var.ingress_annotations
          
          tls = var.enable_tls ? [
            {
              secretName = var.tls_secret_name
              hosts      = [var.ingress_host]
            }
          ] : []
        }

        resources = var.app_resources

        persistence = {
          enabled      = var.storage_persistence_enabled
          size         = var.storage_size
          storageClass = var.storage_class
        }
      }

      rqworker = {
        queues = var.rqworker_queues
        resources = var.rqworker_resources
      }

      # Disable built-in PostgreSQL and Redis since we're using external ones
      postgresql = {
        enabled = false
      }

      redis = {
        enabled = false
      }
    })
  ]

  depends_on = [
    kubernetes_namespace.labelstudio,
    kubernetes_secret.docker_registry,
    kubernetes_secret.enterprise_license,
    kubernetes_secret.postgresql_password,
    kubernetes_secret.redis_password
  ]
}

# =============================================================================
# INGRESS CLASS (if needed)
# =============================================================================

resource "kubernetes_manifest" "nginx_ingress_class" {
  count = var.ingress_enabled ? 1 : 0
  
  manifest = {
    apiVersion = "networking.k8s.io/v1"
    kind       = "IngressClass"
    metadata = {
      name = "nginx"
      annotations = {
        "ingressclass.kubernetes.io/is-default-class" = "true"
      }
    }
    spec = {
      controller = "k8s.io/ingress-nginx"
    }
  }
}

# =============================================================================
# WAIT FOR DEPLOYMENT
# =============================================================================

# Wait for Label Studio deployment to be ready
resource "time_sleep" "wait_for_deployment" {
  depends_on = [helm_release.labelstudio]
  
  create_duration = "60s"
}