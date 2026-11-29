# Validate local deployment prerequisites.
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

$requiredCommands = @('az')
foreach ($commandName in $requiredCommands) {
    if (-not (Get-Command $commandName -ErrorAction SilentlyContinue)) {
        throw "Required command not found: $commandName"
    }
}

Write-Host 'Azure CLI is available. TODO: Add Azure CLI version, login, subscription, and Bicep checks.'
