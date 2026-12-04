@description('Workspace provisioning mode: create or existing')
@allowed([
  'create'
  'existing'
])
param workspaceMode string

@description('Log Analytics workspace name')
param workspaceName string

@description('Resource group containing the workspace')
param workspaceResourceGroupName string = resourceGroup().name

@description('Azure region for a newly created workspace')
param location string = resourceGroup().location

@description('Workspace SKU for a newly created workspace')
@allowed([
  'PerGB2018'
])
param workspaceSku string = 'PerGB2018'

@description('Workspace data retention in days')
@minValue(30)
@maxValue(730)
param retentionInDays int = 30

// ------------------------------------------------------------
// Create a new Log Analytics workspace
// ------------------------------------------------------------

resource newWorkspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' = if (workspaceMode == 'create') {
  name: workspaceName
  location: location
  properties: {
    sku: {
      name: workspaceSku
    }
    retentionInDays: retentionInDays
    features: {
      enableLogAccessUsingOnlyResourcePermissions: true
    }
  }
}

// ------------------------------------------------------------
// Reference an existing Log Analytics workspace
// ------------------------------------------------------------

resource existingWorkspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' existing = if (workspaceMode == 'existing') {
  name: workspaceName
  scope: resourceGroup(workspaceResourceGroupName)
}

// ------------------------------------------------------------
// Common workspace outputs
// ------------------------------------------------------------

output workspaceId string = workspaceMode == 'create'
  ? newWorkspace.id
  : existingWorkspace.id

output workspaceNameOutput string = workspaceName

output workspaceLocation string = workspaceMode == 'create'
  ? newWorkspace.location
  : existingWorkspace.location

output workspaceCustomerId string = workspaceMode == 'create'
  ? newWorkspace.properties.customerId
  : existingWorkspace.properties.customerId
