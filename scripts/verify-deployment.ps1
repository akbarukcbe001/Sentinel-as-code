# Verify deployed Azure and Sentinel resources.
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ResourceGroupName
)

$ErrorActionPreference = 'Stop'
Write-Host "TODO: Verify deployment resources in resource group: $ResourceGroupName"
