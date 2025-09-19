# Azure Infrastructure for Label Tool - Modular Architecture

This Terraform configuration uses a **modular architecture** to deploy a complete Azure infrastructure stack for a label tool application. The modular design promotes reusability, maintainability, and better organization.

## 🏗️ Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                     Resource Group                          │
│                                                             │
│  ┌─────────────────┐    ┌──────────────────────────────────┐ │
│  │   Key Vault     │    │     Networking Module           │ │
│  │    Module       │    │                                  │ │
│  │                 │    │  ┌─────────────┐ ┌─────────────┐ │ │
│  │ - Secrets       │    │  │ AKS Subnet  │ │ DB Subnet   │ │ │
│  │ - Access Policy │    │  │             │ │             │ │ │
│  └─────────────────┘    │  └─────────────┘ └─────────────┘ │ │
│                         │  - NSGs         - Private DNS   │ │
│                         └──────────────────────────────────┘ │
│  ┌─────────────────┐    ┌─────────────────┐                 │
│  │   AKS Module    │    │ PostgreSQL      │                 │
│  │                 │    │   Module        │                 │
│  │ - K8s Cluster   │    │                 │                 │
│  │ - Log Analytics │    │ - Flexible Srv  │                 │
│  │ - Auto-scaling  │    │ - Database      │                 │
│  │ - RBAC          │    │ - Firewall      │                 │
│  └─────────────────┘    └─────────────────┘                 │
│                                                             │
│  ┌─────────────────┐                                        │
│  │  Redis Module   │                                        │
│  │                 │                                        │
│  │ - Cache Config  │                                        │
│  │ - SSL/TLS       │                                        │
│  │ - Authentication│                                        │
│  └─────────────────┘                                        │
└─────────────────────────────────────────────────────────────┘
```

## 📁 Modular File Structure

```
C:\temp\labeltool\
├── main.tf                    # Root module - orchestrates all modules
├── variables.tf               # Root module variables and naming logic
├── outputs.tf                 # Root module outputs (aggregates module outputs)
├── versions.tf                # Provider versions and requirements
├── terraform.tfvars.example   # Example variable values
├── README.md                  # This documentation
├── README-modules.md          # Module-specific documentation
└── modules/                   # Reusable modules directory
    ├── networking/            # Networking module
    │   ├── main.tf           # VNet, subnets, NSGs, Private DNS
    │   ├── variables.tf      # Networking input variables
    │   └── outputs.tf        # Networking outputs
    ├── aks/                  # AKS module
    │   ├── main.tf           # K8s cluster and Log Analytics
    │   ├── variables.tf      # AKS input variables
    │   └── outputs.tf        # AKS outputs
    ├── postgresql/           # PostgreSQL module
    │   ├── main.tf           # Flexible server and database
    │   ├── variables.tf      # PostgreSQL input variables
    │   └── outputs.tf        # PostgreSQL outputs
    ├── redis/               # Redis module
    │   ├── main.tf           # Cache configuration
    │   ├── variables.tf      # Redis input variables
    │   └── outputs.tf        # Redis outputs
    └── keyvault/            # Key Vault module
        ├── main.tf           # Key Vault and secrets
        ├── variables.tf      # Key Vault input variables
        └── outputs.tf        # Key Vault outputs
```

## 🧩 Module Descriptions

### 🌐 Networking Module (`modules/networking/`)
**Purpose**: Provides network foundation for all services
- **Virtual Network** with configurable address space
- **AKS Subnet** with appropriate sizing for Kubernetes nodes
- **PostgreSQL Subnet** with service delegation for flexible servers
- **Network Security Groups** with security rules
- **Private DNS Zone** for PostgreSQL private networking

**Key Features**:
- Subnet delegation for PostgreSQL Flexible Server
- NSG rules allowing HTTP/HTTPS for AKS
- PostgreSQL-specific security rules
- Private DNS zone linking

### ⚙️ AKS Module (`modules/aks/`)
**Purpose**: Manages Kubernetes cluster and monitoring
- **AKS Cluster** with system-assigned managed identity
- **Node Pool** with auto-scaling capabilities
- **Log Analytics Workspace** for container insights
- **Network Integration** with Azure CNI
- **RBAC Assignment** for network access

**Key Features**:
- Auto-scaling node pools
- Azure Monitor integration
- Network policy support
- Managed identity configuration

### 🗄️ PostgreSQL Module (`modules/postgresql/`)
**Purpose**: Provides managed database services
- **Flexible Server** with private networking
- **Database Creation** with UTF-8 support
- **Firewall Rules** for Azure services
- **High Availability** (configurable)

**Key Features**:
- Private endpoint integration
- Configurable backup retention
- Zone redundancy options
- SSL enforcement

### 🔄 Redis Module (`modules/redis/`)
**Purpose**: Provides caching and session management
- **Redis Cache** with configurable SKU
- **SSL/TLS Encryption** enabled by default
- **Authentication** configured
- **Performance Tier** selection

**Key Features**:
- Multiple SKU options (Basic/Standard/Premium)
- TLS version enforcement
- Access key management

### 🔐 Key Vault Module (`modules/keyvault/`)
**Purpose**: Centralized secrets management
- **Key Vault** with soft delete protection
- **Access Policies** for users and AKS
- **Secret Storage** for connection strings
- **Secure Integration** with other modules

**Key Features**:
- Automatic secret creation from other modules
- AKS service principal access
- User access policy configuration

## 🔧 Module Benefits

### ✅ **Reusability**
- Modules can be used across different environments
- Easy to create dev/staging/prod with different configurations
- Modules can be versioned and shared across projects

### ✅ **Maintainability**
- Clear separation of concerns
- Easier to update individual components
- Reduced complexity in root configuration

### ✅ **Testability**
- Each module can be tested independently
- Easier to validate specific functionality
- Improved troubleshooting capabilities

### ✅ **Scalability**
- Easy to add new modules for additional services
- Configuration changes isolated to relevant modules
- Better resource organization

## 🚀 Quick Start

### 1. Configure Variables
```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
```

### 2. Initialize and Deploy
```powershell
terraform init
terraform plan
terraform apply
```

### 3. Module-Specific Operations

#### Scale AKS Nodes
```powershell
# Update aks_node_count in terraform.tfvars
terraform apply -target=module.aks
```

#### Update Network Security
```powershell
# Modify networking module variables
terraform apply -target=module.networking
```

#### Add Database Users
```powershell
# Update PostgreSQL module configuration
terraform apply -target=module.postgresql
```

## 🔧 Module Configuration Examples

### Environment-Specific Module Usage

#### Development Environment
```hcl
# In terraform.tfvars
environment = "dev"
aks_node_count = 1
redis_sku_name = "Basic"
postgres_high_availability_enabled = false
```

#### Production Environment
```hcl
# In terraform.tfvars
environment = "prod"
aks_node_count = 3
aks_min_count = 2
aks_max_count = 10
redis_sku_name = "Premium"
postgres_high_availability_enabled = true
```

### Custom Module Configuration

You can override specific module configurations:

```hcl
# Example: Custom AKS configuration
module "aks" {
  source = "./modules/aks"
  
  # Override defaults
  node_vm_size = "Standard_D4s_v3"
  enable_auto_scaling = true
  min_count = 3
  max_count = 20
  
  # ... other variables
}
```

## 🔍 Module Outputs Usage

### Access Module Outputs
```powershell
# AKS cluster information
terraform output aks_cluster_name
terraform output aks_cluster_fqdn

# PostgreSQL connection details
terraform output postgres_server_fqdn
terraform output -raw postgres_connection_string

# Redis cache details
terraform output redis_cache_hostname
terraform output -raw redis_primary_access_key

# Key Vault information
terraform output key_vault_name
terraform output key_vault_uri
```

### Module Dependencies

The modules have the following dependency chain:
```
networking → (aks, postgresql) → keyvault
```

- **Networking** must be deployed first
- **AKS** and **PostgreSQL** depend on networking
- **Redis** is independent
- **Key Vault** depends on AKS and PostgreSQL for secret storage

## 🔄 Module Updates and Versioning

### Updating Individual Modules
```powershell
# Update only the AKS module
terraform plan -target=module.aks
terraform apply -target=module.aks

# Update networking and dependent modules
terraform plan -target=module.networking -target=module.aks -target=module.postgresql
terraform apply -target=module.networking -target=module.aks -target=module.postgresql
```

### Module Versioning (Future Enhancement)
```hcl
# Example of using versioned modules (for future use)
module "aks" {
  source  = "git::https://github.com/company/terraform-azure-aks.git?ref=v2.1.0"
  version = "~> 2.1"
  
  # variables...
}
```

## 🆘 Troubleshooting Modules

### Module-Specific Issues

#### Networking Module
```powershell
# Check subnet configurations
terraform state show module.networking.azurerm_subnet.aks
terraform state show module.networking.azurerm_subnet.postgres
```

#### AKS Module
```powershell
# Verify AKS cluster status
terraform state show module.aks.azurerm_kubernetes_cluster.main
az aks show --resource-group $(terraform output -raw resource_group_name) --name $(terraform output -raw aks_cluster_name)
```

#### PostgreSQL Module
```powershell
# Check PostgreSQL server configuration
terraform state show module.postgresql.azurerm_postgresql_flexible_server.main
```

### Module Dependency Issues
```powershell
# Refresh module dependencies
terraform refresh

# Force recreation of dependent resources
terraform taint module.keyvault.azurerm_key_vault_secret.postgres_connection_string
terraform apply
```

## 📋 Module Checklist

Before deploying:
- [ ] Review each module's variables in `terraform.tfvars`
- [ ] Ensure network address spaces don't conflict
- [ ] Verify PostgreSQL password complexity requirements
- [ ] Check AKS node sizing for your workload requirements
- [ ] Confirm Key Vault access policies meet security requirements
- [ ] Review Redis SKU for performance needs

## 🔮 Future Enhancements

Potential module improvements:
- **Container Registry Module** for AKS image storage
- **Application Gateway Module** for ingress
- **Storage Account Module** for blob storage
- **Monitoring Module** for advanced observability
- **Backup Module** for automated backups
- **Security Module** for Azure Security Center integration

The modular architecture makes these additions straightforward and maintainable!