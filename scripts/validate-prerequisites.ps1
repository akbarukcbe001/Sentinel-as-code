
# Validate local deployment prerequisites.
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$TenantId,

    [Parameter(Mandatory = $true)]
    [string]$SubscriptionId,

    [Parameter(Mandatory = $true)]
    [string]$ResourceGroupName,

    [Parameter(Mandatory = $true)]
    [ValidateSet('create', 'existing')]
    [string]$WorkspaceMode,

    [Parameter(Mandatory = $true)]
    [string]$WorkspaceName,

    [Parameter(Mandatory = $false)]
    [string]$WorkspaceResourceGroupName
)

$ErrorActionPreference = 'Stop'

Write-Host "`nChecking deployment prerequisites..." -ForegroundColor Cyan

# 1. Check required commands
$requiredCommands = @('az')

foreach ($commandName in $requiredCommands) {
    if (-not (Get-Command $commandName -ErrorAction SilentlyContinue)) {
        throw "Required command not found: $commandName"
    }
}

Write-Host "[PASS] Azure CLI is installed."

# 2. Check Azure CLI version
$versionJson = az version --output json | ConvertFrom-Json

if ($LASTEXITCODE -ne 0 -or -not $versionJson) {
    throw "Unable to determine Azure CLI version."
}

$azVersion = $versionJson.PSObject.Properties['azure-cli'].Value

if (-not $azVersion) {
    throw "Azure CLI version information is missing."
}

Write-Host "[PASS] Azure CLI version: $azVersion"

# 3. Check Bicep installation
az bicep version

if ($LASTEXITCODE -ne 0) {
    throw "Bicep CLI is not installed or is unavailable."
}

Write-Host "[PASS] Bicep is available."

# 4. Check Azure login
$accountJson = az account show --output json 2>$null

if ($LASTEXITCODE -ne 0 -or -not $accountJson) {
    throw "Azure CLI is not logged in. Run az login before continuing."
}

$account = $accountJson | ConvertFrom-Json

Write-Host "[PASS] Azure CLI is authenticated."

# 5. Validate tenant
if ($account.tenantId -ne $TenantId) {
    throw "Tenant mismatch. Expected: $TenantId; Current: $($account.tenantId)"
}

Write-Host "[PASS] Azure Tenant ID matches."

# 6. Validate subscription access
az account set --subscription $SubscriptionId

if ($LASTEXITCODE -ne 0) {
    throw "Unable to select subscription: $SubscriptionId"
}

$selectedAccount = az account show --output json | ConvertFrom-Json

if ($selectedAccount.id -ne $SubscriptionId) {
    throw "Subscription mismatch. Expected: $SubscriptionId; Current: $($selectedAccount.id)"
}

Write-Host "[PASS] Azure Subscription is accessible."

# 7. Validate deployment resource group
$resourceGroup = az group show `
    --name $ResourceGroupName `
    --subscription $SubscriptionId `
    --output json 2>$null

if ($LASTEXITCODE -ne 0 -or -not $resourceGroup) {
    throw "Deployment Resource Group '$ResourceGroupName' does not exist or is not accessible."
}

Write-Host "[PASS] Deployment Resource Group exists."

# 8. Validate workspace when reusing an existing workspace
if ($WorkspaceMode -eq 'existing') {

    if (-not $WorkspaceResourceGroupName) {
        $WorkspaceResourceGroupName = $ResourceGroupName
    }

    $workspaceJson = az monitor log-analytics workspace show `
        --resource-group $WorkspaceResourceGroupName `
        --workspace-name $WorkspaceName `
        --subscription $SubscriptionId `
        --output json 2>$null

    if ($LASTEXITCODE -ne 0 -or -not $workspaceJson) {
        throw "Existing Log Analytics workspace '$WorkspaceName' was not found or is not accessible."
    }

    $workspace = $workspaceJson | ConvertFrom-Json

    Write-Host "[PASS] Existing Log Analytics workspace found."
    Write-Host "Workspace ID: $($workspace.id)"
    Write-Host "Workspace Location: $($workspace.location)"
    Write-Host "Workspace SKU: $($workspace.sku.name)"
}
else {
    Write-Host "[INFO] Workspace will be created: $WorkspaceName"
}

Write-Host "`nAll prerequisite checks passed." -ForegroundColor Green
