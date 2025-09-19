# versions.tf
# Terraform and provider version constraints

terraform {
  required_version = ">= 1.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.4"
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.9"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.12"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.24"
    }
  }

  # Optional: Configure remote state backend
  # Uncomment and configure the backend block below for production use
  # backend "azurerm" {
  #   resource_group_name  = "terraform-state-rg"
  #   storage_account_name = "terraformstatestorage"
  #   container_name       = "tfstate"
  #   key                  = "labeltool.terraform.tfstate"
  # }
}

# Configure the Microsoft Azure Provider
provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy    = true
      recover_soft_deleted_key_vaults = true
    }
    
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
    
    log_analytics_workspace {
      permanently_delete_on_destroy = true
    }
  }
}

# Configure the Random Provider
provider "random" {
  # No specific configuration required
}

# Configure the Time Provider
provider "time" {
  # No specific configuration required
}

# Configure the Helm Provider (will be configured after AKS is created)
provider "helm" {
  # Configuration will be done via environment variables or separate config
}

# Configure the Kubernetes Provider (will be configured after AKS is created)
provider "kubernetes" {
  # Configuration will be done via environment variables or separate config
}