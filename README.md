# Terraform Azure Infrastructure with Label Studio Enterprise

This project provides a complete Terraform solution for deploying a production-ready Azure infrastructure with AKS, PostgreSQL, Redis, and Label Studio Enterprise for machine learning data labeling workflows.

## 🏗️ Architecture Overview

The infrastructure consists of modular Terraform components:

- **Networking Module**: Virtual network with subnets, security groups, and private DNS
- **AKS Module**: Kubernetes cluster with auto-scaling, monitoring, and RBAC
- **PostgreSQL Module**: Flexible server with private endpoints and SSL
- **Redis Module**: Cache service with SSL/TLS encryption
- **Key Vault Module**: Centralized secrets management
- **Label Studio Module**: Enterprise ML data labeling platform

```
┌─────────────────────────────────────────────────────────────┐
│                     Resource Group                          │
│                                                             │
│  ┌─────────────────┐    ┌──────────────────────────────────┐ │
│  │   Key Vault     │    │        Virtual Network          │ │
│  │                 │    │                                  │ │
│  │ - Secrets       │    │  ┌─────────────┐ ┌─────────────┐ │ │
│  │ - Connection    │    │  │ AKS Subnet  │ │ DB Subnet   │ │ │
│  │   Strings       │    │  │             │ │             │ │ │
│  └─────────────────┘    │  └─────────────┘ └─────────────┘ │ │
│                         └──────────────────────────────────┘ │
│  ┌─────────────────┐    ┌─────────────────┐                 │
│  │   AKS Cluster   │    │   PostgreSQL    │                 │
│  │                 │    │ Flexible Server │                 │
│  │ - Auto-scaling  │    │                 │                 │
│  │ - Azure CNI     │    │ - Private DNS   │                 │
│  │ - Monitoring    │    │ - Subnet Deleg. │                 │
│  │ + Label Studio  │    └─────────────────┘                 │
│  └─────────────────┘                                        │
│                         ┌─────────────────┐                 │
│  ┌─────────────────┐    │ Log Analytics   │                 │
│  │   Redis Cache   │    │   Workspace     │                 │
│  │                 │    │                 │                 │
│  │ - Standard SKU  │    │ - AKS Monitoring│                 │
│  │ - SSL enabled   │    └─────────────────┘                 │
│  └─────────────────┘                                        │
└─────────────────────────────────────────────────────────────┘
```

## � Prerequisites

### Required Tools
- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- [Azure CLI](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli) >= 2.30.0
- [kubectl](https://kubernetes.io/docs/tasks/tools/install-kubectl/) >= 1.20
- [Helm](https://helm.sh/docs/intro/install/) >= 3.6.3

### Required Credentials
- Azure subscription with appropriate permissions
- Label Studio Enterprise license (from HumanSignal)
- Docker registry credentials for `heartexlabs` images

### Azure Permissions
Your Azure service principal or user account needs:
- `Contributor` role on the subscription or resource group
- `User Access Administrator` role for Key Vault access policies
- `AKS Cluster Admin` role for Kubernetes operations

## 🚀 Quick Start

### 1. Clone and Configure

```powershell
# Navigate to the project directory
cd C:\temp\labeltool

# Initialize Terraform
terraform init
```

### 2. Configure Variables

Copy the example variables file and customize it:

```powershell
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your specific values:

```hcl
# Basic Configuration
resource_name_prefix = "mylabs"
environment = "prod"
location = "East US"

# AKS Configuration
aks_kubernetes_version = "1.28.3"
aks_node_count = 3
aks_node_vm_size = "Standard_D2s_v3"

# Database Configuration
postgresql_administrator_login = "psqladmin"
postgresql_administrator_password = "YourSecurePassword123!"

# Label Studio Enterprise (optional)
deploy_labelstudio = true
labelstudio_enterprise_license = "your-license-key"
labelstudio_docker_registry_password = "your-docker-password"
labelstudio_ingress_host = "labelstudio.yourdomain.com"
```

### 3. Deploy Infrastructure

```powershell
# Review the deployment plan
terraform plan

# Deploy the infrastructure
terraform apply
```

### 4. Configure kubectl

```powershell
# Get AKS credentials
az aks get-credentials --resource-group $(terraform output -raw resource_group_name) --name $(terraform output -raw aks_cluster_name)

# Verify connection
kubectl get nodes
```

### 5. Access Label Studio (if deployed)

```powershell
# Get the Label Studio URL
terraform output labelstudio_url

# Or access via port forwarding
kubectl port-forward svc/label-studio-ls-app 8080:80 -n label-studio
```
├── terraform.tfvars.example   # Example variable values
└── README.md                  # This file
```

## 🔧 Prerequisites

1. **Azure CLI** installed and authenticated
   ```powershell
   az login
   az account set --subscription "your-subscription-id"
   ```

2. **Terraform** installed (version >= 1.0)
   ```powershell
   # Install via Chocolatey
   choco install terraform
   
   # Or download from https://www.terraform.io/downloads.html
   ```

3. **kubectl** installed (for AKS management)
   ```powershell
   az aks install-cli
   ```

## 🚀 Quick Start

### 1. Configure Variables

Copy the example variables file and customize it:

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your specific values:

```hcl
# Required: Set a strong password for PostgreSQL
postgres_administrator_password = "YourSecurePassword123!"

# Optional: Customize naming
company_prefix = "mumtaz"
project_name = "labeltool"
environment = "dev"
location = "East US"
```

### 2. Initialize Terraform

```powershell
terraform init
```

### 3. Plan Deployment

```powershell
terraform plan
```

### 4. Deploy Infrastructure

```powershell
terraform apply
```

### 5. Connect to AKS Cluster

```powershell
# Get AKS credentials
az aks get-credentials --resource-group $(terraform output -raw resource_group_name) --name $(terraform output -raw aks_cluster_name)

# Verify connection
kubectl get nodes
```

## 🏷️ Naming Convention

Resources follow a consistent naming pattern:
```
{company_prefix}-{project_name}-{environment}-{resource_type}
```

### Examples

With default values (`company_prefix = "mumtaz"`, `project_name = "labeltool"`, `environment = "dev"`):

| Resource Type | Example Name |
|---------------|--------------|
| Resource Group | `mumtaz-labeltool-dev-rg` |
| AKS Cluster | `mumtaz-labeltool-dev-aks` |
| PostgreSQL Server | `mumtaz-labeltool-dev-psql` |
| Redis Cache | `mumtaz-labeltool-dev-redis` |
| Virtual Network | `mumtaz-labeltool-dev-vnet` |
| Key Vault | `mumtaz-labeltool-dev-kv` |

## ⚙️ Configuration Options

### Environment-Specific Settings

#### Development
```hcl
environment = "dev"
aks_node_count = 1
redis_sku_name = "Basic"
postgres_high_availability_enabled = false
```

#### Staging
```hcl
environment = "staging"
aks_node_count = 2
redis_sku_name = "Standard"
postgres_high_availability_enabled = false
```

#### Production
```hcl
environment = "prod"
aks_node_count = 3
aks_min_count = 2
aks_max_count = 10
redis_sku_name = "Premium"
postgres_high_availability_enabled = true
postgres_geo_redundant_backup_enabled = true
```

### Customizing Resource Names

You can override the naming convention for specific resources:

```hcl
# Use custom names instead of naming convention
resource_group_name = "my-custom-rg"
aks_cluster_name = "my-k8s-cluster"
postgres_server_name = "my-database-server"
redis_cache_name = "my-cache"
```

## 🔐 Security Features

- **Private PostgreSQL**: Deployed in a delegated subnet with private DNS
- **Network Security Groups**: Restrict traffic between subnets
- **Key Vault Integration**: Store connection strings and secrets securely
- **AKS Identity**: System-assigned managed identity for secure Azure resource access
- **SSL/TLS**: Redis cache configured with SSL/TLS encryption

## 📊 Monitoring and Logging

- **Log Analytics Workspace**: Centralized logging for AKS
- **Azure Monitor**: Container insights for AKS monitoring
- **PostgreSQL Logs**: Integrated with Azure monitoring

## 🔍 Useful Commands

### Terraform Operations
```powershell
# Format Terraform files
terraform fmt

# Validate configuration
terraform validate

# Show current state
terraform show

# List resources
terraform state list

# Destroy infrastructure
terraform destroy
```

### AKS Operations
```powershell
# Get AKS credentials
az aks get-credentials --resource-group $(terraform output -raw resource_group_name) --name $(terraform output -raw aks_cluster_name)

# View cluster info
kubectl cluster-info

# Get nodes
kubectl get nodes

# Get all pods
kubectl get pods --all-namespaces

# Scale node pool
az aks scale --resource-group $(terraform output -raw resource_group_name) --name $(terraform output -raw aks_cluster_name) --node-count 3
```

### Database Operations
```powershell
# Connect to PostgreSQL (from within VNet)
psql "$(terraform output -raw postgres_connection_string)"

# Get connection details
terraform output postgres_server_fqdn
terraform output postgres_administrator_login
```

### Redis Operations
```powershell
# Get Redis connection details
terraform output redis_cache_hostname
terraform output redis_cache_ssl_port

# Connect using redis-cli (if installed)
redis-cli -h $(terraform output -raw redis_cache_hostname) -p $(terraform output -raw redis_cache_ssl_port) --tls
```

## 🏷️ Resource Tags

All resources are tagged with:
- `Project`: Project name
- `Environment`: Environment (dev/staging/prod)
- `ManagedBy`: "terraform"
- `CreatedDate`: Deployment date
- Custom tags from `common_tags` variable

## 🚨 Important Notes

1. **PostgreSQL Password**: Must be provided in `terraform.tfvars` and should be complex
2. **Cost Management**: Monitor costs, especially for production environments
3. **Backup Strategy**: Configure appropriate backup retention for production
4. **Network Security**: Review NSG rules for your specific requirements
5. **Key Vault Access**: AKS has read access to Key Vault secrets

## 🔄 Updates and Maintenance

### Updating Kubernetes Version
```powershell
# Check available versions
az aks get-versions --location "East US"

# Update variable and apply
# aks_kubernetes_version = "1.29.0"
terraform apply
```

### Scaling AKS Nodes
```powershell
# Update variables and apply
# aks_node_count = 5
terraform apply
```

## 🆘 Troubleshooting

### Common Issues

1. **AKS Creation Fails**: Check if service principal has sufficient permissions
2. **PostgreSQL Connection Issues**: Verify subnet delegation and private DNS configuration
3. **Key Vault Access Denied**: Ensure proper access policies are configured

### Getting Help

- Check Terraform state: `terraform state show azurerm_kubernetes_cluster.main`
- View Azure portal for resource status
- Check AKS logs: `az aks show --resource-group RG_NAME --name AKS_NAME`

## 📝 License

This Terraform configuration is provided as-is for educational and development purposes.