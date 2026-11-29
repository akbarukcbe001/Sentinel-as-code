# Enable/configure Microsoft Sentinel after infrastructure deployment.
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$WorkspaceResourceId
)

$ErrorActionPreference = 'Stop'
Write-Host "TODO: Add Sentinel solution enablement for workspace: $WorkspaceResourceId"
