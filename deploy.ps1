#Requires -Version 5.1

<#
.SYNOPSIS
    Deploy Azure Infrastructure with Label Studio Enterprise using Terraform

.DESCRIPTION
    This script automates the deployment of Azure infrastructure including:
    - AKS Cluster
    - PostgreSQL Flexible Server
    - Redis Cache
    - Key Vault
    - Label Studio Enterprise (optional)

.PARAMETER ConfigFile
    Path to terraform.tfvars file (default: terraform.tfvars)

.PARAMETER SkipValidation
    Skip prerequisite validation checks

.PARAMETER PlanOnly
    Only run terraform plan without applying changes

.PARAMETER AutoApprove
    Skip confirmation prompts for terraform apply

.PARAMETER DestroyMode
    Run terraform destroy instead of apply

.PARAMETER InstallTools
    Install missing tools (Terraform, Azure CLI, kubectl, Helm)

.EXAMPLE
    .\deploy.ps1
    # Basic deployment with default settings

.EXAMPLE
    .\deploy.ps1 -PlanOnly
    # Only show what would be deployed

.EXAMPLE
    .\deploy.ps1 -AutoApprove
    # Deploy without confirmation prompts

.EXAMPLE
    .\deploy.ps1 -DestroyMode
    # Destroy all infrastructure
#>

[CmdletBinding()]
param(
    [Parameter()]
    [string]$ConfigFile = "terraform.tfvars",
    
    [Parameter()]
    [switch]$SkipValidation,
    
    [Parameter()]
    [switch]$PlanOnly,
    
    [Parameter()]
    [switch]$AutoApprove,
    
    [Parameter()]
    [switch]$DestroyMode,
    
    [Parameter()]
    [switch]$InstallTools
)

# Script configuration
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

# Color output functions
function Write-Success { param($Message) Write-Host "✅ $Message" -ForegroundColor Green }
function Write-Info { param($Message) Write-Host "ℹ️  $Message" -ForegroundColor Cyan }
function Write-Warning { param($Message) Write-Host "⚠️  $Message" -ForegroundColor Yellow }
function Write-Error { param($Message) Write-Host "❌ $Message" -ForegroundColor Red }
function Write-Header { param($Message) Write-Host "`n🚀 $Message" -ForegroundColor Magenta }

# Validation functions
function Test-CommandExists {
    param([string]$Command)
    try {
        Get-Command $Command -ErrorAction Stop | Out-Null
        return $true
    }
    catch {
        return $false
    }
}

function Test-AzureLogin {
    try {
        $account = az account show --query "user.name" -o tsv 2>$null
        if ($account) {
            Write-Success "Azure CLI authenticated as: $account"
            return $true
        }
        return $false
    }
    catch {
        return $false
    }
}

function Test-TerraformVersion {
    try {
        $version = terraform version -json | ConvertFrom-Json
        $versionNumber = [Version]$version.terraform_version
        $requiredVersion = [Version]"1.0.0"
        
        if ($versionNumber -ge $requiredVersion) {
            Write-Success "Terraform version: $($version.terraform_version)"
            return $true
        }
        else {
            Write-Error "Terraform version $($version.terraform_version) is below required version 1.0.0"
            return $false
        }
    }
    catch {
        Write-Error "Failed to check Terraform version"
        return $false
    }
}

# Installation functions
function Test-IsAdmin {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Install-Chocolatey {
    if (-not (Test-CommandExists "choco")) {
        Write-Info "Installing Chocolatey package manager..."
        try {
            Set-ExecutionPolicy Bypass -Scope Process -Force
            [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
            Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
            
            # Refresh environment variables
            $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
            
            Write-Success "Chocolatey installed successfully"
            return $true
        }
        catch {
            Write-Error "Failed to install Chocolatey: $($_.Exception.Message)"
            return $false
        }
    }
    else {
        Write-Success "Chocolatey is already installed"
        return $true
    }
}

function Install-Terraform {
    if (-not (Test-CommandExists "terraform")) {
        Write-Info "Installing Terraform..."
        try {
            choco install terraform -y
            
            # Refresh environment variables
            $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
            
            if (Test-CommandExists "terraform") {
                Write-Success "Terraform installed successfully"
                terraform version
                return $true
            }
            else {
                Write-Error "Terraform installation failed - command not found after installation"
                return $false
            }
        }
        catch {
            Write-Error "Failed to install Terraform: $($_.Exception.Message)"
            return $false
        }
    }
    else {
        Write-Success "Terraform is already installed"
        return $true
    }
}

function Install-AzureCLI {
    if (-not (Test-CommandExists "az")) {
        Write-Info "Installing Azure CLI..."
        try {
            # Download and install Azure CLI MSI
            $msiUrl = "https://aka.ms/installazurecliwindows"
            $msiPath = "$env:TEMP\AzureCLI.msi"
            
            Write-Info "Downloading Azure CLI installer..."
            Invoke-WebRequest -Uri $msiUrl -OutFile $msiPath
            
            Write-Info "Installing Azure CLI (this may take a few minutes)..."
            Start-Process msiexec.exe -ArgumentList "/i", $msiPath, "/quiet", "/norestart" -Wait
            
            # Clean up
            Remove-Item $msiPath -Force -ErrorAction SilentlyContinue
            
            # Refresh environment variables
            $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
            
            if (Test-CommandExists "az") {
                Write-Success "Azure CLI installed successfully"
                az version
                return $true
            }
            else {
                Write-Error "Azure CLI installation failed - command not found after installation"
                return $false
            }
        }
        catch {
            Write-Error "Failed to install Azure CLI: $($_.Exception.Message)"
            return $false
        }
    }
    else {
        Write-Success "Azure CLI is already installed"
        return $true
    }
}

function Install-Kubectl {
    if (-not (Test-CommandExists "kubectl")) {
        Write-Info "Installing kubectl..."
        try {
            choco install kubernetes-cli -y
            
            # Refresh environment variables
            $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
            
            if (Test-CommandExists "kubectl") {
                Write-Success "kubectl installed successfully"
                kubectl version --client
                return $true
            }
            else {
                Write-Error "kubectl installation failed - command not found after installation"
                return $false
            }
        }
        catch {
            Write-Error "Failed to install kubectl: $($_.Exception.Message)"
            return $false
        }
    }
    else {
        Write-Success "kubectl is already installed"
        return $true
    }
}

function Install-Helm {
    if (-not (Test-CommandExists "helm")) {
        Write-Info "Installing Helm..."
        try {
            choco install kubernetes-helm -y
            
            # Refresh environment variables
            $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
            
            if (Test-CommandExists "helm") {
                Write-Success "Helm installed successfully"
                helm version
                return $true
            }
            else {
                Write-Error "Helm installation failed - command not found after installation"
                return $false
            }
        }
        catch {
            Write-Error "Failed to install Helm: $($_.Exception.Message)"
            return $false
        }
    }
    else {
        Write-Success "Helm is already installed"
        return $true
    }
}

function Install-AllTools {
    Write-Header "Installing Required Tools"
    
    # Check if running as administrator
    if (-not (Test-IsAdmin)) {
        Write-Error "Installing tools requires administrator privileges."
        Write-Info "Please run PowerShell as Administrator and try again."
        Write-Info "Right-click PowerShell and select 'Run as Administrator'"
        return $false
    }
    
    Write-Success "Running with administrator privileges"
    
    $installationSuccess = $true
    
    # Install Chocolatey first (needed for most tools)
    if (-not (Install-Chocolatey)) {
        $installationSuccess = $false
    }
    
    # Install each tool
    if (-not (Install-Terraform)) {
        $installationSuccess = $false
    }
    
    if (-not (Install-AzureCLI)) {
        $installationSuccess = $false
    }
    
    if (-not (Install-Kubectl)) {
        $installationSuccess = $false
    }
    
    if (-not (Install-Helm)) {
        $installationSuccess = $false
    }
    
    if ($installationSuccess) {
        Write-Success "All tools installed successfully!"
        Write-Info "You may need to restart your PowerShell session for all changes to take effect."
        Write-Info "Next steps:"
        Write-Info "  1. Restart PowerShell"
        Write-Info "  2. Run: az login"
        Write-Info "  3. Run: .\deploy.ps1"
    }
    else {
        Write-Error "Some tools failed to install. Please check the errors above."
    }
    
    return $installationSuccess
}

function Validate-Prerequisites {
    Write-Header "Validating Prerequisites"
    
    $validationPassed = $true
    
    # Check required commands
    $requiredCommands = @("terraform", "az", "kubectl", "helm")
    foreach ($cmd in $requiredCommands) {
        if (Test-CommandExists $cmd) {
            Write-Success "$cmd is available"
        }
        else {
            Write-Error "$cmd is not installed or not in PATH"
            $validationPassed = $false
        }
    }
    
    # Check Terraform version
    if (-not (Test-TerraformVersion)) {
        $validationPassed = $false
    }
    
    # Check Azure authentication
    if (-not (Test-AzureLogin)) {
        Write-Warning "Azure CLI not authenticated"
        Write-Info "Run: az login"
        $validationPassed = $false
    }
    
    # Check if terraform.tfvars exists
    if (-not (Test-Path $ConfigFile)) {
        Write-Warning "Configuration file '$ConfigFile' not found"
        if (Test-Path "terraform.tfvars.example") {
            Write-Info "Copy terraform.tfvars.example to $ConfigFile and configure your values"
            Write-Info "Command: cp terraform.tfvars.example $ConfigFile"
        }
        $validationPassed = $false
    }
    else {
        Write-Success "Configuration file '$ConfigFile' found"
    }
    
    if (-not $validationPassed) {
        Write-Error "Prerequisites validation failed. Please fix the issues above."
        Write-Info ""
        Write-Info "💡 Quick Fix: Run this script with -InstallTools to automatically install missing tools:"
        Write-Info "   .\deploy.ps1 -InstallTools"
        Write-Info ""
        exit 1
    }
    
    Write-Success "All prerequisites validated successfully"
}

function Initialize-Terraform {
    Write-Header "Initializing Terraform"
    
    try {
        Write-Info "Running terraform init..."
        terraform init -upgrade
        
        if ($LASTEXITCODE -ne 0) {
            throw "Terraform init failed with exit code $LASTEXITCODE"
        }
        
        Write-Success "Terraform initialization completed"
    }
    catch {
        Write-Error "Terraform initialization failed: $($_.Exception.Message)"
        exit 1
    }
}

function Invoke-TerraformPlan {
    Write-Header "Creating Terraform Plan"
    
    try {
        Write-Info "Running terraform plan..."
        
        if (Test-Path $ConfigFile) {
            terraform plan -var-file="$ConfigFile" -out="terraform.tfplan"
        }
        else {
            terraform plan -out="terraform.tfplan"
        }
        
        if ($LASTEXITCODE -ne 0) {
            throw "Terraform plan failed with exit code $LASTEXITCODE"
        }
        
        Write-Success "Terraform plan completed successfully"
        
        if ($PlanOnly) {
            Write-Info "Plan-only mode enabled. Exiting without applying changes."
            exit 0
        }
    }
    catch {
        Write-Error "Terraform plan failed: $($_.Exception.Message)"
        exit 1
    }
}

function Invoke-TerraformApply {
    Write-Header "Applying Terraform Configuration"
    
    try {
        if (-not $AutoApprove -and -not $DestroyMode) {
            Write-Warning "This will create Azure resources that may incur costs."
            $confirmation = Read-Host "Do you want to proceed? (yes/no)"
            if ($confirmation -ne "yes") {
                Write-Info "Deployment cancelled by user"
                exit 0
            }
        }
        
        Write-Info "Running terraform apply..."
        
        if ($AutoApprove) {
            terraform apply -auto-approve "terraform.tfplan"
        }
        else {
            terraform apply "terraform.tfplan"
        }
        
        if ($LASTEXITCODE -ne 0) {
            throw "Terraform apply failed with exit code $LASTEXITCODE"
        }
        
        Write-Success "Terraform apply completed successfully"
    }
    catch {
        Write-Error "Terraform apply failed: $($_.Exception.Message)"
        exit 1
    }
}

function Invoke-TerraformDestroy {
    Write-Header "Destroying Terraform Infrastructure"
    
    try {
        Write-Warning "This will PERMANENTLY DELETE all Azure resources created by this Terraform configuration."
        Write-Warning "This action cannot be undone!"
        
        if (-not $AutoApprove) {
            $confirmation = Read-Host "Are you absolutely sure you want to destroy all resources? Type 'destroy' to confirm"
            if ($confirmation -ne "destroy") {
                Write-Info "Destroy operation cancelled by user"
                exit 0
            }
        }
        
        Write-Info "Running terraform destroy..."
        
        if (Test-Path $ConfigFile) {
            if ($AutoApprove) {
                terraform destroy -var-file="$ConfigFile" -auto-approve
            }
            else {
                terraform destroy -var-file="$ConfigFile"
            }
        }
        else {
            if ($AutoApprove) {
                terraform destroy -auto-approve
            }
            else {
                terraform destroy
            }
        }
        
        if ($LASTEXITCODE -ne 0) {
            throw "Terraform destroy failed with exit code $LASTEXITCODE"
        }
        
        Write-Success "Infrastructure destroyed successfully"
    }
    catch {
        Write-Error "Terraform destroy failed: $($_.Exception.Message)"
        exit 1
    }
}

function Show-DeploymentInfo {
    Write-Header "Deployment Information"
    
    try {
        Write-Info "Getting deployment outputs..."
        
        # Get key outputs
        $resourceGroup = terraform output -raw resource_group_name 2>$null
        $aksCluster = terraform output -raw aks_cluster_name 2>$null
        $labelStudioUrl = terraform output -raw labelstudio_url 2>$null
        
        Write-Success "Deployment completed successfully!"
        Write-Host ""
        Write-Host "📋 Key Information:" -ForegroundColor Yellow
        
        if ($resourceGroup) {
            Write-Host "   Resource Group: $resourceGroup"
        }
        
        if ($aksCluster) {
            Write-Host "   AKS Cluster: $aksCluster"
        }
        
        if ($labelStudioUrl -and $labelStudioUrl -ne "Not deployed") {
            Write-Host "   Label Studio URL: $labelStudioUrl"
        }
        
        Write-Host ""
        Write-Host "🔧 Next Steps:" -ForegroundColor Yellow
        
        if ($aksCluster -and $resourceGroup) {
            Write-Host "   1. Configure kubectl:"
            Write-Host "      az aks get-credentials --resource-group $resourceGroup --name $aksCluster"
        }
        
        Write-Host "   2. Verify deployment:"
        Write-Host "      kubectl get nodes"
        Write-Host "      kubectl get pods --all-namespaces"
        
        if ($labelStudioUrl -and $labelStudioUrl -ne "Not deployed") {
            Write-Host "   3. Access Label Studio:"
            Write-Host "      Open: $labelStudioUrl"
            Write-Host "      Or port-forward: kubectl port-forward svc/label-studio-ls-app 8080:80 -n label-studio"
        }
        
        Write-Host ""
        Write-Host "📚 Documentation:" -ForegroundColor Yellow
        Write-Host "   - README.md - General documentation"
        Write-Host "   - LABEL_STUDIO_DEPLOYMENT.md - Label Studio specific guide"
    }
    catch {
        Write-Warning "Could not retrieve all deployment information: $($_.Exception.Message)"
    }
}

function Main {
    $startTime = Get-Date
    
    Write-Host "=" * 80 -ForegroundColor Magenta
    Write-Host "🏗️  Azure Infrastructure Deployment Script" -ForegroundColor Magenta
    Write-Host "=" * 80 -ForegroundColor Magenta
    Write-Host "Started at: $($startTime.ToString('yyyy-MM-dd HH:mm:ss'))" -ForegroundColor Gray
    Write-Host ""
    
    try {
        # Change to script directory (robust across different invocation contexts)
        $scriptDir = $null
        if ($PSCommandPath) {
            # When the script is executed, $PSCommandPath contains the full script path
            $scriptDir = Split-Path -Parent $PSCommandPath
        }
        elseif ($PSScriptRoot) {
            # When dot-sourced or in some hosts, $PSScriptRoot contains the script folder
            $scriptDir = $PSScriptRoot
        }
        elseif ($MyInvocation.MyCommand.Path) {
            # Fallback to legacy MyInvocation path
            $scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
        }
        else {
            # Final fallback to the current location
            $scriptDir = Get-Location
        }
        if ($scriptDir) {
            Set-Location $scriptDir
        }
        
        # Handle tool installation mode
        if ($InstallTools) {
            Install-AllTools
            return
        }
        
        # Validate prerequisites
        if (-not $SkipValidation) {
            Validate-Prerequisites
        }
        
        # Initialize Terraform
        Initialize-Terraform
        
        if ($DestroyMode) {
            # Destroy infrastructure
            Invoke-TerraformDestroy
        }
        else {
            # Deploy infrastructure
            Invoke-TerraformPlan
            
            if (-not $PlanOnly) {
                Invoke-TerraformApply
                Show-DeploymentInfo
            }
        }
        
        $endTime = Get-Date
        $duration = $endTime - $startTime
        
        Write-Host ""
        Write-Host "=" * 80 -ForegroundColor Green
        Write-Success "Operation completed successfully!"
        Write-Host "Duration: $($duration.ToString('hh\:mm\:ss'))" -ForegroundColor Gray
        Write-Host "=" * 80 -ForegroundColor Green
    }
    catch {
        $endTime = Get-Date
        $duration = $endTime - $startTime
        
        Write-Host ""
        Write-Host "=" * 80 -ForegroundColor Red
        Write-Error "Operation failed: $($_.Exception.Message)"
        Write-Host "Duration: $($duration.ToString('hh\:mm\:ss'))" -ForegroundColor Gray
        Write-Host "=" * 80 -ForegroundColor Red
        exit 1
    }
}


Main