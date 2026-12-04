
targetScope = 'subscription'

// ============================================================
// PARAMETERS
// ============================================================

@description('Resource group provisioning mode: create or existing')
@allowed([
  'create'
  'existing'
])
param resourceGroupMode string

@description('Resource group containing the Sentinel workspace')
param workspaceResourceGroupName string

@description('Azure region for a newly created resource group')
param resourceGroupLocation string

@description('Workspace provisioning mode: create or existing')
@allowed([
  'create'
  'existing'
])
param workspaceMode string

@description('Log Analytics workspace name')
param workspaceName string

@description('Azure region for a newly created workspace')
param location string

@description('Workspace SKU')
@allowed([
  'PerGB2018'
])
param workspaceSku string = 'PerGB2018'

@description('Workspace data retention period')
@minValue(30)
@maxValue(730)
param retentionInDays int = 30

// ============================================================
// RESOURCE GROUP MODULE
// ============================================================

module resourceGroupDeployment './modules/resource-group.bicep' = if (resourceGroupMode == 'create') {
  name: 'sentinel-resource-group-deployment'
  params: {
    resourceGroupName: workspaceResourceGroupName
    location: resourceGroupLocation
  }
}

// ============================================================
// LOG ANALYTICS WORKSPACE MODULE
// ============================================================

module logAnalytics './modules/log-analytics.bicep' = {
  name: 'log-analytics-workspace-deployment'
  scope: resourceGroup(workspaceResourceGroupName)
  params: {
    workspaceMode: workspaceMode
    workspaceName: workspaceName
    location: location
    workspaceSku: workspaceSku
    retentionInDays: retentionInDays
  }
  dependsOn: [
    resourceGroupDeployment
  ]
}

// ============================================================
// MICROSOFT SENTINEL MODULE
// ============================================================

module sentinel './modules/sentinel.bicep' = {
  name: 'sentinel-enablement'
  scope: resourceGroup(workspaceResourceGroupName)
  params: {
    workspaceName: workspaceName
  }
  dependsOn: [
    logAnalytics
  ]
}

// ============================================================
// OUTPUTS
// ============================================================

output workspaceId string = logAnalytics.outputs.workspaceId

output workspaceNameOutput string = logAnalytics.outputs.workspaceNameOutput

output workspaceLocation string = logAnalytics.outputs.workspaceLocation

output workspaceCustomerId string = logAnalytics.outputs.workspaceCustomerId

output sentinelDeploymentStatus string = 'Sentinel infrastructure deployment completed'
