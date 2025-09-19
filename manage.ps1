#Requires -Version 5.1

<#
.SYNOPSIS
    Quick operations script for Label Studio Infrastructure

.DESCRIPTION
    Provides quick commands for common infrastructure operations:
    - Status checks
    - Resource information
    - Kubectl configuration
    - Port forwarding
    - Log viewing

.PARAMETER Operation
    The operation to perform:
    - status: Check deployment status
    - info: Show resource information
    - connect: Configure kubectl
    - forward: Port forward to Label Studio
    - logs: View Label Studio logs
    - scale: Scale AKS or Label Studio
    - backup: Create backup commands
    - cleanup: Clean up local files

.EXAMPLE
    .\manage.ps1 -Operation status
    # Check deployment status

.EXAMPLE
    .\manage.ps1 -Operation connect
    # Configure kubectl access

.EXAMPLE
    .\manage.ps1 -Operation forward
    # Port forward to Label Studio
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateSet("status", "info", "connect", "forward", "logs", "scale", "backup", "cleanup")]
    [string]$Operation
)

# Color output functions
function Write-Success { param($Message) Write-Host "✅ $Message" -ForegroundColor Green }
function Write-Info { param($Message) Write-Host "ℹ️  $Message" -ForegroundColor Cyan }
function Write-Warning { param($Message) Write-Host "⚠️  $Message" -ForegroundColor Yellow }
function Write-Error { param($Message) Write-Host "❌ $Message" -ForegroundColor Red }
function Write-Header { param($Message) Write-Host "`n🔧 $Message" -ForegroundColor Magenta }

function Get-TerraformOutput {
    param([string]$OutputName)
    try {
        $output = terraform output -raw $OutputName 2>$null
        if ($LASTEXITCODE -eq 0 -and $output -and $output -ne "null") {
            return $output
        }
        return $null
    }
    catch {
        return $null
    }
}

function Show-Status {
    Write-Header "Deployment Status"
    
    # Check if Terraform state exists
    if (-not (Test-Path ".terraform")) {
        Write-Error "Terraform not initialized. Run .\deploy.ps1 first."
        return
    }
    
    # Check Terraform state
    try {
        $stateList = terraform state list 2>$null
        if ($LASTEXITCODE -eq 0 -and $stateList) {
            Write-Success "Terraform state found with $($stateList.Count) resources"
        }
        else {
            Write-Warning "No Terraform state found or empty state"
            return
        }
    }
    catch {
        Write-Error "Failed to check Terraform state"
        return
    }
    
    # Get basic info
    $resourceGroup = Get-TerraformOutput "resource_group_name"
    $aksCluster = Get-TerraformOutput "aks_cluster_name"
    $labelStudioUrl = Get-TerraformOutput "labelstudio_url"
    
    if ($resourceGroup) {
        Write-Success "Resource Group: $resourceGroup"
        
        # Check Azure resources
        try {
            $rgStatus = az group show --name $resourceGroup --query "properties.provisioningState" -o tsv 2>$null
            if ($rgStatus -eq "Succeeded") {
                Write-Success "Resource Group Status: $rgStatus"
            }
            else {
                Write-Warning "Resource Group Status: $rgStatus"
            }
        }
        catch {
            Write-Warning "Could not verify Resource Group status"
        }
    }
    
    if ($aksCluster) {
        Write-Success "AKS Cluster: $aksCluster"
        
        # Check AKS status
        try {
            $aksStatus = az aks show --resource-group $resourceGroup --name $aksCluster --query "powerState.code" -o tsv 2>$null
            if ($aksStatus -eq "Running") {
                Write-Success "AKS Status: $aksStatus"
                
                # Check kubectl access
                $kubectlContext = kubectl config current-context 2>$null
                if ($LASTEXITCODE -eq 0) {
                    Write-Success "Kubectl configured: $kubectlContext"
                    
                    # Check nodes
                    $nodes = kubectl get nodes --no-headers 2>$null
                    if ($LASTEXITCODE -eq 0) {
                        $nodeCount = ($nodes | Measure-Object).Count
                        Write-Success "AKS Nodes: $nodeCount nodes ready"
                    }
                }
                else {
                    Write-Warning "Kubectl not configured. Run manage.ps1 -Operation connect"
                }
            }
            else {
                Write-Warning "AKS Status: $aksStatus"
            }
        }
        catch {
            Write-Warning "Could not verify AKS status"
        }
    }
    
    if ($labelStudioUrl -and $labelStudioUrl -ne "Not deployed") {
        Write-Success "Label Studio URL: $labelStudioUrl"
        
        # Check Label Studio pods
        try {
            $lsPods = kubectl get pods -n label-studio --no-headers 2>$null
            if ($LASTEXITCODE -eq 0) {
                $runningPods = ($lsPods | Where-Object { $_ -match "Running" } | Measure-Object).Count
                $totalPods = ($lsPods | Measure-Object).Count
                Write-Success "Label Studio Pods: $runningPods/$totalPods running"
            }
        }
        catch {
            Write-Warning "Could not check Label Studio pod status"
        }
    }
    else {
        Write-Info "Label Studio: Not deployed"
    }
}

function Show-Info {
    Write-Header "Resource Information"
    
    Write-Host "🏗️  Infrastructure Outputs:" -ForegroundColor Yellow
    terraform output 2>$null
    
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Failed to get Terraform outputs. Ensure infrastructure is deployed."
        return
    }
    
    $resourceGroup = Get-TerraformOutput "resource_group_name"
    $aksCluster = Get-TerraformOutput "aks_cluster_name"
    
    if ($resourceGroup) {
        Write-Host "`n🔍 Azure Resources in $resourceGroup" -ForegroundColor Yellow
        az resource list --resource-group $resourceGroup --output table 2>$null
    }
    
    if ($aksCluster) {
        Write-Host "`n☸️  Kubernetes Resources:" -ForegroundColor Yellow
        kubectl get all --all-namespaces 2>$null
    }
}

function Connect-Kubectl {
    Write-Header "Configuring Kubectl Access"
    
    $resourceGroup = Get-TerraformOutput "resource_group_name"
    $aksCluster = Get-TerraformOutput "aks_cluster_name"
    
    if (-not $resourceGroup -or -not $aksCluster) {
        Write-Error "Could not get AKS information. Ensure infrastructure is deployed."
        return
    }
    
    try {
        Write-Info "Getting AKS credentials..."
        az aks get-credentials --resource-group $resourceGroup --name $aksCluster --overwrite-existing
        
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Kubectl configured successfully"
            
            Write-Info "Testing connection..."
            kubectl get nodes
            
            if ($LASTEXITCODE -eq 0) {
                Write-Success "Kubectl connection verified"
            }
        }
        else {
            Write-Error "Failed to configure kubectl"
        }
    }
    catch {
        Write-Error "Failed to configure kubectl: $($_.Exception.Message)"
    }
}

function Start-PortForward {
    Write-Header "Port Forwarding to Label Studio"
    
    # Check if Label Studio is deployed
    $labelStudioUrl = Get-TerraformOutput "labelstudio_url"
    if (-not $labelStudioUrl -or $labelStudioUrl -eq "Not deployed") {
        Write-Error "Label Studio is not deployed"
        return
    }
    
    try {
        # Check if service exists
        kubectl get svc label-studio-ls-app -n label-studio --no-headers 2>$null | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Error "Label Studio service not found. Check deployment status."
            return
        }
        
        Write-Success "Label Studio service found"
        Write-Info "Starting port forwarding on http://localhost:8080"
        Write-Warning "Press Ctrl+C to stop port forwarding"
        
        kubectl port-forward svc/label-studio-ls-app 8080:80 -n label-studio
    }
    catch {
        Write-Error "Port forwarding failed: $($_.Exception.Message)"
    }
}

function Show-Logs {
    Write-Header "Label Studio Logs"
    
    # Check if Label Studio is deployed
    $labelStudioUrl = Get-TerraformOutput "labelstudio_url"
    if (-not $labelStudioUrl -or $labelStudioUrl -eq "Not deployed") {
        Write-Error "Label Studio is not deployed"
        return
    }
    
    try {
        Write-Info "Getting Label Studio application logs..."
        kubectl logs -l app.kubernetes.io/name=label-studio-ls-app -n label-studio --tail=50
        
        Write-Info "`nGetting Label Studio worker logs..."
        kubectl logs -l app.kubernetes.io/name=label-studio-ls-rqworker -n label-studio --tail=20
    }
    catch {
        Write-Error "Failed to get logs: $($_.Exception.Message)"
    }
}

function Show-ScaleOptions {
    Write-Header "Scaling Options"
    
    $aksCluster = Get-TerraformOutput "aks_cluster_name"
    $resourceGroup = Get-TerraformOutput "resource_group_name"
    
    if ($aksCluster -and $resourceGroup) {
        Write-Host "🔧 AKS Scaling Commands:" -ForegroundColor Yellow
        Write-Host "   Scale nodes: az aks scale --resource-group $resourceGroup --name $aksCluster --node-count 5"
        Write-Host "   Enable auto-scaling: az aks update --resource-group $resourceGroup --name $aksCluster --enable-cluster-autoscaler --min-count 2 --max-count 10"
        Write-Host ""
    }
    
    $labelStudioUrl = Get-TerraformOutput "labelstudio_url"
    if ($labelStudioUrl -and $labelStudioUrl -ne "Not deployed") {
        Write-Host "🏷️  Label Studio Scaling Commands:" -ForegroundColor Yellow
        Write-Host "   Scale app: kubectl scale deployment/label-studio-ls-app --replicas=3 -n label-studio"
        Write-Host "   Scale workers: kubectl scale deployment/label-studio-ls-rqworker-default --replicas=5 -n label-studio"
        Write-Host "   View current scale: kubectl get deployments -n label-studio"
        Write-Host ""
    }
    
    Write-Host "📊 Current Status:" -ForegroundColor Yellow
    if ($aksCluster) {
        kubectl get nodes 2>$null
    }
    if ($labelStudioUrl -and $labelStudioUrl -ne "Not deployed") {
        kubectl get deployments -n label-studio 2>$null
    }
}

function Show-BackupCommands {
    Write-Header "Backup Commands"
    
    $resourceGroup = Get-TerraformOutput "resource_group_name"
    $postgresServer = Get-TerraformOutput "postgresql_server_name"
    
    Write-Host "💾 Terraform State Backup:" -ForegroundColor Yellow
    Write-Host "   terraform state pull > terraform-state-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').json"
    Write-Host ""
    
    if ($postgresServer) {
        Write-Host "🗄️  PostgreSQL Backup:" -ForegroundColor Yellow
        Write-Host "   # Automated backups are enabled by default"
        Write-Host "   # Point-in-time restore available"
        Write-Host "   az postgres flexible-server restore --resource-group $resourceGroup --name '$postgresServer-restored' --source-server $postgresServer --restore-time '2024-01-01T10:00:00Z'"
        Write-Host ""
    }
    
    Write-Host "☸️  Kubernetes Backup:" -ForegroundColor Yellow
    Write-Host "   kubectl get all --all-namespaces -o yaml > k8s-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').yaml"
    Write-Host "   kubectl get pvc -n label-studio -o yaml > pvc-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').yaml"
}

function Invoke-Cleanup {
    Write-Header "Cleanup Local Files"
    
    $filesToClean = @(
        "terraform.tfplan",
        "terraform.tfstate.backup",
        ".terraform.lock.hcl"
    )
    
    foreach ($file in $filesToClean) {
        if (Test-Path $file) {
            Write-Info "Removing $file"
            Remove-Item $file -Force
        }
    }
    
    if (Test-Path ".terraform") {
        $choice = Read-Host "Remove .terraform directory? This will require terraform init again (y/N)"
        if ($choice -eq "y" -or $choice -eq "Y") {
            Write-Info "Removing .terraform directory"
            Remove-Item ".terraform" -Recurse -Force
        }
    }
    
    Write-Success "Cleanup completed"
}

# Main execution
try {
    switch ($Operation) {
        "status" { Show-Status }
        "info" { Show-Info }
        "connect" { Connect-Kubectl }
        "forward" { Start-PortForward }
        "logs" { Show-Logs }
        "scale" { Show-ScaleOptions }
        "backup" { Show-BackupCommands }
        "cleanup" { Invoke-Cleanup }
    }
}
catch {
    Write-Error "Operation failed: $($_.Exception.Message)"
    exit 1
}