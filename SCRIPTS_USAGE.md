# PowerShell Deployment Scripts Usage Guide

This directory contains two PowerShell scripts to help you deploy and manage your Azure infrastructure with Label Studio Enterprise.

## 📁 Scripts Overview

### `deploy.ps1` - Main Deployment Script
Automates the complete Terraform deployment process with validation and error handling.

### `manage.ps1` - Management Operations Script
Provides quick commands for common post-deployment operations.

## 🚀 Quick Start

### 0. Install Required Tools (If Needed)

If you don't have the required tools installed, you can install them automatically:

```powershell
# Option 1: Run the dedicated installation script (Recommended)
.\install-tools.ps1

# Option 2: Use the deploy script with -InstallTools flag
.\deploy.ps1 -InstallTools
```

**Note**: Tool installation requires administrator privileges. Right-click PowerShell and select "Run as Administrator".

### 1. Initial Deployment

```powershell
# Basic deployment
.\deploy.ps1

# Plan only (review changes without applying)
.\deploy.ps1 -PlanOnly

# Auto-approve (no prompts)
.\deploy.ps1 -AutoApprove

# Skip prerequisite validation
.\deploy.ps1 -SkipValidation
```

### 2. Post-Deployment Management

```powershell
# Check deployment status
.\manage.ps1 -Operation status

# Get resource information
.\manage.ps1 -Operation info

# Configure kubectl access
.\manage.ps1 -Operation connect

# Port forward to Label Studio
.\manage.ps1 -Operation forward

# View Label Studio logs
.\manage.ps1 -Operation logs

# Show scaling commands
.\manage.ps1 -Operation scale

# Show backup commands
.\manage.ps1 -Operation backup

# Clean up local files
.\manage.ps1 -Operation cleanup
```

## 🔧 Detailed Usage

### Deploy Script Parameters

| Parameter | Description | Example |
|-----------|-------------|---------|
| `-ConfigFile` | Custom tfvars file | `.\deploy.ps1 -ConfigFile "prod.tfvars"` |
| `-PlanOnly` | Only show planned changes | `.\deploy.ps1 -PlanOnly` |
| `-AutoApprove` | Skip confirmation prompts | `.\deploy.ps1 -AutoApprove` |
| `-SkipValidation` | Skip prerequisite checks | `.\deploy.ps1 -SkipValidation` |
| `-DestroyMode` | Destroy infrastructure | `.\deploy.ps1 -DestroyMode` |
| `-InstallTools` | Install missing tools | `.\deploy.ps1 -InstallTools` |

### Management Operations

| Operation | Purpose | Output |
|-----------|---------|--------|
| `status` | Check deployment health | Shows resource status and connectivity |
| `info` | Display resource details | Terraform outputs and Azure resources |
| `connect` | Configure kubectl | Sets up AKS access |
| `forward` | Port forward to Label Studio | Starts localhost:8080 forwarding |
| `logs` | View application logs | Shows Label Studio pod logs |
| `scale` | Show scaling commands | Displays kubectl and az CLI commands |
| `backup` | Show backup procedures | Lists backup commands |
| `cleanup` | Remove local files | Cleans terraform temp files |

## 📋 Prerequisites

Before running the scripts, ensure you have:

### Required Tools
- **PowerShell 5.1+** (Windows PowerShell or PowerShell Core)
- **Terraform >= 1.0** - [Download](https://www.terraform.io/downloads.html)
- **Azure CLI >= 2.30** - [Install](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli)
- **kubectl >= 1.20** - [Install](https://kubernetes.io/docs/tasks/tools/install-kubectl/)
- **Helm >= 3.6.3** - [Install](https://helm.sh/docs/intro/install/)

### Azure Authentication
```powershell
# Login to Azure
az login

# Set subscription (if multiple)
az account set --subscription "your-subscription-id"

# Verify authentication
az account show
```

### Configuration File
```powershell
# Copy example configuration
cp terraform.tfvars.example terraform.tfvars

# Edit with your values
notepad terraform.tfvars
```

## 🎯 Common Workflows

### First-Time Deployment

```powershell
# 1. Prepare configuration
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values

# 2. Review what will be created
.\deploy.ps1 -PlanOnly

# 3. Deploy infrastructure
.\deploy.ps1

# 4. Configure kubectl access
.\manage.ps1 -Operation connect

# 5. Check deployment status
.\manage.ps1 -Operation status
```

### Daily Operations

```powershell
# Check system health
.\manage.ps1 -Operation status

# Access Label Studio via port forwarding
.\manage.ps1 -Operation forward
# Then open: http://localhost:8080

# View recent logs
.\manage.ps1 -Operation logs

# Scale resources if needed
.\manage.ps1 -Operation scale
```

### Updating Configuration

```powershell
# 1. Edit terraform.tfvars with new values

# 2. Plan changes
.\deploy.ps1 -PlanOnly

# 3. Apply updates
.\deploy.ps1 -AutoApprove
```

### Cleanup and Destroy

```powershell
# Destroy all infrastructure
.\deploy.ps1 -DestroyMode

# Clean up local files
.\manage.ps1 -Operation cleanup
```

## 🛠️ Troubleshooting

### Script Execution Policy

If you get execution policy errors:

```powershell
# Check current policy
Get-ExecutionPolicy

# Set policy for current user
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Or bypass for single execution
powershell -ExecutionPolicy Bypass -File .\deploy.ps1
```

### Common Issues

#### Prerequisites Not Met
```powershell
# Install all tools automatically (requires Admin)
.\install-tools.ps1

# Or use the deploy script
.\deploy.ps1 -InstallTools

# The script will check and report missing tools
.\deploy.ps1
# Follow the error messages to install missing components
```

#### Azure Authentication Issues
```powershell
# Re-authenticate
az login
az account show

# Check subscriptions
az account list --output table
```

#### Terraform State Issues
```powershell
# Refresh state
terraform refresh

# Clean up and re-initialize
.\manage.ps1 -Operation cleanup
terraform init
```

#### Kubernetes Access Issues
```powershell
# Reconfigure kubectl
.\manage.ps1 -Operation connect

# Check current context
kubectl config current-context
kubectl get nodes
```

### Getting Help

Each script includes detailed help:

```powershell
# Get help for deploy script
Get-Help .\deploy.ps1 -Full

# Get help for manage script
Get-Help .\manage.ps1 -Full
```

## 📊 Script Features

### Deploy Script Features
- ✅ Prerequisites validation
- ✅ Terraform initialization
- ✅ Plan and apply with error handling
- ✅ Colored output and progress indicators
- ✅ Deployment timing and summary
- ✅ Post-deployment information display

### Manage Script Features
- ✅ Real-time status checking
- ✅ Resource information display
- ✅ Kubectl configuration automation
- ✅ Port forwarding for local access
- ✅ Log viewing and monitoring
- ✅ Scaling command generation
- ✅ Backup procedure documentation

## 🔐 Security Notes

- Scripts validate Azure authentication before proceeding
- Terraform state is handled securely
- No sensitive information is logged or displayed
- All Azure operations use your authenticated session
- Port forwarding is limited to localhost access

---

**These scripts make deploying and managing your Label Studio Enterprise infrastructure simple and reliable! 🚀**