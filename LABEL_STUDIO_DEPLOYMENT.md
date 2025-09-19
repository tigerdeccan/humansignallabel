# Label Studio Enterprise Deployment Guide

This guide provides step-by-step instructions for deploying Label Studio Enterprise on your AKS cluster using Terraform and Helm.

## 📋 Prerequisites

Before deploying Label Studio Enterprise, ensure you have:

1. **Label Studio Enterprise License** from HumanSignal
2. **Docker Registry Access** to heartexlabs images
3. **AKS Cluster** deployed (via our Terraform modules)
4. **PostgreSQL and Redis** deployed and accessible
5. **kubectl** configured to access your AKS cluster
6. **Helm 3.6.3+** installed

## 🔧 Required Credentials

You'll need to obtain the following from HumanSignal/Heartex:

### 1. Enterprise License
- **License Key**: A string license key, or
- **License URL**: A URL pointing to your license file

### 2. Docker Registry Credentials
- **Username**: `heartexlabs` (default)
- **Password**: Provided by HumanSignal support

## 🚀 Deployment Steps

### Step 1: Configure Variables

Edit your `terraform.tfvars` file with the required Label Studio configuration:

```hcl
# Enable Label Studio deployment
deploy_labelstudio = true

# Enterprise credentials (REQUIRED)
labelstudio_enterprise_license = "YOUR_LICENSE_KEY_OR_URL"
labelstudio_docker_registry_password = "YOUR_DOCKER_PASSWORD"

# Basic configuration
labelstudio_ingress_host = "labelstudio.yourdomain.com"
labelstudio_enable_tls = true  # for production

# Scaling configuration (adjust based on your needs)
labelstudio_app_replicas = 1
labelstudio_rqworker_queues = {
  high     = { replicas = 1 }
  low      = { replicas = 1 }
  default  = { replicas = 4 }
  critical = { replicas = 1 }
}
```

### Step 2: Deploy Infrastructure

```powershell
# Initialize Terraform (if not already done)
terraform init

# Plan the deployment
terraform plan

# Apply the configuration
terraform apply
```

### Step 3: Verify Deployment

```powershell
# Get AKS credentials
az aks get-credentials --resource-group $(terraform output -raw resource_group_name) --name $(terraform output -raw aks_cluster_name)

# Check Label Studio pods
kubectl get pods -n label-studio

# Check services
kubectl get services -n label-studio

# Check ingress
kubectl get ingress -n label-studio
```

### Step 4: Access Label Studio

```powershell
# Get the access URL
terraform output labelstudio_url

# Or use port forwarding for testing
kubectl port-forward svc/label-studio-ls-app 8080:80 -n label-studio
```

## 🔧 Configuration Options

### Production Configuration

For production environments, consider these settings:

```hcl
# High availability
labelstudio_app_replicas = 3

# Enhanced resources
labelstudio_app_resources = {
  requests = {
    memory = "2048Mi"
    cpu    = "2000m"
  }
  limits = {
    memory = "8192Mi"
    cpu    = "4000m"
  }
}

# Scaled workers
labelstudio_rqworker_queues = {
  high     = { replicas = 2 }
  low      = { replicas = 2 }
  default  = { replicas = 8 }
  critical = { replicas = 2 }
}

# Persistent storage
labelstudio_storage_size = "100Gi"
labelstudio_storage_class = "managed-premium"

# TLS configuration
labelstudio_enable_tls = true
labelstudio_ingress_annotations = {
  "kubernetes.io/ingress.class" = "nginx"
  "cert-manager.io/cluster-issuer" = "letsencrypt-prod"
  "nginx.ingress.kubernetes.io/ssl-redirect" = "true"
}
```

### Development Configuration

For development environments:

```hcl
# Minimal resources
labelstudio_app_replicas = 1
labelstudio_rqworker_queues = {
  high     = { replicas = 1 }
  low      = { replicas = 1 }
  default  = { replicas = 2 }
  critical = { replicas = 1 }
}

# Smaller storage
labelstudio_storage_size = "5Gi"

# No TLS for local development
labelstudio_enable_tls = false
labelstudio_ingress_host = "labelstudio.local"
```

## 🔍 Troubleshooting

### Common Issues

#### 1. License Issues
```powershell
# Check license secret
kubectl get secret lse-license -n label-studio -o yaml

# Verify license content
kubectl get secret lse-license -n label-studio -o jsonpath='{.data.license}' | base64 -d
```

#### 2. Image Pull Issues
```powershell
# Check Docker registry secret
kubectl get secret heartex-pull-key -n label-studio -o yaml

# Test image pull
kubectl run test-pod --image=heartexlabs/label-studio-enterprise:latest -n label-studio
```

#### 3. Database Connection Issues
```powershell
# Check PostgreSQL connectivity
kubectl run pg-test --rm -i --tty --image=postgres:14 -n label-studio -- bash
# Inside the pod:
# psql -h YOUR_POSTGRES_HOST -U psqladmin -d labeldb

# Check Redis connectivity
kubectl run redis-test --rm -i --tty --image=redis:6 -n label-studio -- bash
# Inside the pod:
# redis-cli -h YOUR_REDIS_HOST -p 6380 --tls
```

#### 4. Pod Status Issues
```powershell
# Check pod logs
kubectl logs -l app.kubernetes.io/name=label-studio-ls-app -n label-studio

# Check pod events
kubectl describe pod -l app.kubernetes.io/name=label-studio-ls-app -n label-studio

# Check resource constraints
kubectl top pods -n label-studio
```

### Useful Commands

```powershell
# Get all Label Studio resources
kubectl get all -n label-studio

# Watch pod status
kubectl get pods -n label-studio -w

# Port forward to access locally
kubectl port-forward svc/label-studio-ls-app 8080:80 -n label-studio

# Check Helm release status
helm status label-studio -n label-studio

# Update Label Studio via Helm
helm upgrade label-studio heartex/label-studio -n label-studio -f custom-values.yaml

# Restart deployments
kubectl rollout restart deployment/label-studio-ls-app -n label-studio
kubectl rollout restart deployment/label-studio-ls-rqworker -n label-studio
```

## 📊 Monitoring and Maintenance

### Health Checks

```powershell
# Check application health
curl http://labelstudio.yourdomain.com/health/

# Check worker queues
kubectl exec -it deployment/label-studio-ls-app -n label-studio -- python manage.py rq info
```

### Scaling Operations

```powershell
# Scale app replicas
kubectl scale deployment/label-studio-ls-app --replicas=3 -n label-studio

# Scale specific worker queue
kubectl scale deployment/label-studio-ls-rqworker-default --replicas=6 -n label-studio
```

### Backup and Restore

```powershell
# Backup persistent volumes
kubectl get pvc -n label-studio

# Create volume snapshots (if supported by your storage class)
kubectl create volumesnapshot label-studio-backup --volume-name=label-studio-data -n label-studio
```

## 🚨 Security Considerations

1. **Network Policies**: Consider implementing Kubernetes network policies
2. **Pod Security Standards**: Enable pod security standards for the namespace
3. **Secrets Management**: Use Azure Key Vault for secrets management
4. **TLS/SSL**: Always enable TLS for production deployments
5. **RBAC**: Implement proper RBAC for Label Studio service accounts

## 📞 Support

For Label Studio Enterprise specific issues:
- Contact HumanSignal Support: https://support.humansignal.com/
- Check Documentation: https://docs.humansignal.com/
- Community Slack: https://slack.labelstud.io/

For Terraform/Infrastructure issues:
- Check this repository's documentation
- Review Terraform state and logs
- Verify Azure resource configurations