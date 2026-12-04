
@description('Name of the Log Analytics workspace')
param workspaceName string

// ------------------------------------------------------------
// Reference the Log Analytics workspace
// This module is deployed in the workspace resource group.
// ------------------------------------------------------------

resource workspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' existing = {
  name: workspaceName
}

// ------------------------------------------------------------
// Enable Microsoft Sentinel
// ------------------------------------------------------------

resource sentinelOnboarding 'Microsoft.SecurityInsights/onboardingStates@2024-03-01' = {
  name: 'default'
  scope: workspace
  properties: {}
}

// ------------------------------------------------------------
// Outputs
// ------------------------------------------------------------

output sentinelOnboardingResourceId string = sentinelOnboarding.id

output sentinelStatus string = 'Microsoft Sentinel enabled'
