# modules/labelstudio/outputs.tf
# Label Studio Enterprise module outputs

output "helm_release_name" {
  description = "Name of the Helm release"
  value       = helm_release.labelstudio.name
}

output "helm_release_namespace" {
  description = "Namespace of the Helm release"
  value       = helm_release.labelstudio.namespace
}

output "helm_release_version" {
  description = "Version of the Helm release"
  value       = helm_release.labelstudio.version
}

output "helm_release_status" {
  description = "Status of the Helm release"
  value       = helm_release.labelstudio.status
}

output "kubernetes_namespace" {
  description = "Kubernetes namespace for Label Studio"
  value       = kubernetes_namespace.labelstudio.metadata[0].name
}

output "ingress_hostname" {
  description = "Hostname for accessing Label Studio"
  value       = var.ingress_enabled ? var.ingress_host : null
}

output "ingress_url" {
  description = "Full URL for accessing Label Studio"
  value       = var.ingress_enabled ? (var.enable_tls ? "https://${var.ingress_host}" : "http://${var.ingress_host}") : null
}

output "app_replicas" {
  description = "Number of Label Studio app replicas"
  value       = var.app_replicas
}

output "rqworker_config" {
  description = "RQ worker configuration"
  value = {
    high_replicas     = var.rqworker_queues.high.replicas
    low_replicas      = var.rqworker_queues.low.replicas
    default_replicas  = var.rqworker_queues.default.replicas
    critical_replicas = var.rqworker_queues.critical.replicas
    total_replicas    = var.rqworker_queues.high.replicas + var.rqworker_queues.low.replicas + var.rqworker_queues.default.replicas + var.rqworker_queues.critical.replicas
  }
}

output "database_config" {
  description = "Database configuration summary"
  value = {
    postgres_host     = var.postgres_host
    postgres_port     = var.postgres_port
    postgres_database = var.postgres_database
    postgres_username = var.postgres_username
    postgres_ssl_mode = var.postgres_ssl_mode
    redis_host        = var.redis_host
    redis_port        = var.redis_port
    redis_database    = var.redis_database
    redis_ssl_enabled = var.redis_ssl_enabled
  }
}

output "resource_requirements" {
  description = "Resource requirements summary"
  value = {
    app_resources      = var.app_resources
    rqworker_resources = var.rqworker_resources
    storage_size       = var.storage_persistence_enabled ? var.storage_size : "No persistent storage"
    storage_class      = var.storage_persistence_enabled ? var.storage_class : "No persistent storage"
  }
}

output "security_config" {
  description = "Security configuration summary"
  value = {
    ssrf_protection_enabled = var.ssrf_protection_enabled
    tls_enabled            = var.enable_tls
    docker_registry_secret = kubernetes_secret.docker_registry.metadata[0].name
    license_secret         = kubernetes_secret.enterprise_license.metadata[0].name
  }
}

output "kubectl_commands" {
  description = "Useful kubectl commands for managing Label Studio"
  value = {
    get_pods              = "kubectl get pods -n ${kubernetes_namespace.labelstudio.metadata[0].name}"
    get_services          = "kubectl get services -n ${kubernetes_namespace.labelstudio.metadata[0].name}"
    get_ingress           = "kubectl get ingress -n ${kubernetes_namespace.labelstudio.metadata[0].name}"
    describe_deployment   = "kubectl describe deployment ${var.release_name}-ls-app -n ${kubernetes_namespace.labelstudio.metadata[0].name}"
    logs_app             = "kubectl logs -l app.kubernetes.io/name=${var.release_name}-ls-app -n ${kubernetes_namespace.labelstudio.metadata[0].name}"
    logs_rqworker        = "kubectl logs -l app.kubernetes.io/name=${var.release_name}-ls-rqworker -n ${kubernetes_namespace.labelstudio.metadata[0].name}"
    port_forward         = "kubectl port-forward svc/${var.release_name}-ls-app 8080:80 -n ${kubernetes_namespace.labelstudio.metadata[0].name}"
  }
}

output "helm_commands" {
  description = "Useful Helm commands for managing Label Studio"
  value = {
    status    = "helm status ${helm_release.labelstudio.name} -n ${helm_release.labelstudio.namespace}"
    upgrade   = "helm upgrade ${helm_release.labelstudio.name} heartex/label-studio -n ${helm_release.labelstudio.namespace} -f values.yaml"
    rollback  = "helm rollback ${helm_release.labelstudio.name} -n ${helm_release.labelstudio.namespace}"
    uninstall = "helm uninstall ${helm_release.labelstudio.name} -n ${helm_release.labelstudio.namespace}"
    history   = "helm history ${helm_release.labelstudio.name} -n ${helm_release.labelstudio.namespace}"
  }
}