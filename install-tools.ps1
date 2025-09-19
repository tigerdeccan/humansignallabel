#Requires -Version 5.1

<#
.SYNOPSIS
    Install required tools for Azure Infrastructure deployment

.DESCRIPTION
    This script installs all the tools needed for the Label Studio Enterprise deployment:
    - Chocolatey (package manager)
    - Terraform (infrastructure as code)
    - Azure CLI (Azure management)
    - kubectl (Kubernetes management)
    - Helm (Kubernetes package manager)

.EXAMPLE
    .\install-tools.ps1
    # Install all required tools

.NOTES
    This script must be run as Administrator to install tools system-wide.
#>

# Check if running as administrator
function Test-IsAdmin {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# Color output functions
function Write-Success { param($Message) Write-Host "✅ $Message" -ForegroundColor Green }
function Write-Info { param($Message) Write-Host "ℹ️  $Message" -ForegroundColor Cyan }
function Write-Warning { param($Message) Write-Host "⚠️  $Message" -ForegroundColor Yellow }
function Write-Error { param($Message) Write-Host "❌ $Message" -ForegroundColor Red }
function Write-Header { param($Message) Write-Host "`n🔧 $Message" -ForegroundColor Magenta }

# Check if a command exists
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

Write-Host "=" * 80 -ForegroundColor Magenta
Write-Host "🛠️  Tool Installation Script for Azure Infrastructure" -ForegroundColor Magenta
Write-Host "=" * 80 -ForegroundColor Magenta
Write-Host ""

# Check administrator privileges
if (-not (Test-IsAdmin)) {
    Write-Error "This script requires administrator privileges to install tools."
    Write-Info ""
    Write-Info "Please follow these steps:"
    Write-Info "1. Right-click on PowerShell"
    Write-Info "2. Select 'Run as Administrator'"
    Write-Info "3. Navigate to this directory: cd '$PWD'"
    Write-Info "4. Run this script again: .\install-tools.ps1"
    Write-Info ""
    Write-Warning "Alternatively, you can run the main script with installation:"
    Write-Info ".\deploy.ps1 -InstallTools"
    exit 1
}

Write-Success "Running with administrator privileges"

Write-Header "Installing Required Tools"

# Set execution policy temporarily
$originalPolicy = Get-ExecutionPolicy
Set-ExecutionPolicy Bypass -Scope Process -Force

try {
    # 1. Install Chocolatey
    Write-Info "Installing Chocolatey package manager..."
    if (-not (Test-CommandExists "choco")) {
        [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
        Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
        
        # Refresh environment
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
        
        if (Test-CommandExists "choco") {
            Write-Success "Chocolatey installed successfully"
        }
        else {
            throw "Chocolatey installation failed"
        }
    }
    else {
        Write-Success "Chocolatey is already installed"
    }

    # 2. Install Terraform
    Write-Info "Installing Terraform..."
    if (-not (Test-CommandExists "terraform")) {
        choco install terraform -y
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
        
        if (Test-CommandExists "terraform") {
            Write-Success "Terraform installed successfully"
            $version = terraform version
            Write-Info "Version: $version"
        }
        else {
            throw "Terraform installation failed"
        }
    }
    else {
        Write-Success "Terraform is already installed"
        $version = terraform version
        Write-Info "Version: $version"
    }

    # 3. Install Azure CLI
    Write-Info "Installing Azure CLI..."
    if (-not (Test-CommandExists "az")) {
        # Use Chocolatey for faster installation
        choco install azure-cli -y
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
        
        if (Test-CommandExists "az") {
            Write-Success "Azure CLI installed successfully"
            $version = az version --query '"azure-cli"' -o tsv
            Write-Info "Version: $version"
        }
        else {
            throw "Azure CLI installation failed"
        }
    }
    else {
        Write-Success "Azure CLI is already installed"
        $version = az version --query '"azure-cli"' -o tsv
        Write-Info "Version: $version"
    }

    # 4. Install kubectl
    Write-Info "Installing kubectl..."
    if (-not (Test-CommandExists "kubectl")) {
        choco install kubernetes-cli -y
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
        
        if (Test-CommandExists "kubectl") {
            Write-Success "kubectl installed successfully"
            $version = kubectl version --client --short
            Write-Info "Version: $version"
        }
        else {
            throw "kubectl installation failed"
        }
    }
    else {
        Write-Success "kubectl is already installed"
        $version = kubectl version --client --short
        Write-Info "Version: $version"
    }

    # 5. Install Helm
    Write-Info "Installing Helm..."
    if (-not (Test-CommandExists "helm")) {
        choco install kubernetes-helm -y
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
        
        if (Test-CommandExists "helm") {
            Write-Success "Helm installed successfully"
            $version = helm version --short
            Write-Info "Version: $version"
        }
        else {
            throw "Helm installation failed"
        }
    }
    else {
        Write-Success "Helm is already installed"
        $version = helm version --short
        Write-Info "Version: $version"
    }

    Write-Host ""
    Write-Host "=" * 80 -ForegroundColor Green
    Write-Success "All tools installed successfully!"
    Write-Host "=" * 80 -ForegroundColor Green
    Write-Host ""
    
    Write-Header "Next Steps"
    Write-Info "1. Close and reopen PowerShell to ensure all PATH changes take effect"
    Write-Info "2. Authenticate with Azure: az login"
    Write-Info "3. Configure your deployment: cp terraform.tfvars.example terraform.tfvars"
    Write-Info "4. Edit terraform.tfvars with your specific values"
    Write-Info "5. Deploy infrastructure: .\deploy.ps1"
    Write-Info ""
    Write-Warning "Please restart PowerShell before proceeding with deployment!"
}
catch {
    Write-Host ""
    Write-Host "=" * 80 -ForegroundColor Red
    Write-Error "Installation failed: $($_.Exception.Message)"
    Write-Host "=" * 80 -ForegroundColor Red
    Write-Info ""
    Write-Info "If you encounter issues, try:"
    Write-Info "1. Check your internet connection"
    Write-Info "2. Disable antivirus temporarily"
    Write-Info "3. Run: choco install <tool-name> manually"
    Write-Info "4. Check Windows Update requirements"
    exit 1
}
finally {
    # Restore execution policy
    Set-ExecutionPolicy $originalPolicy -Scope Process -Force
}