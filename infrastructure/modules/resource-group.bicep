
targetScope = 'subscription'

@description('Name of the resource group to create')
param resourceGroupName string

@description('Azure region for the resource group')
param location string

@description('Tags to apply to the resource group')
param tags object = {
  project: 'Sentinel-as-Code'
  managedBy: 'GitHub Actions'
}

resource deploymentResourceGroup 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: resourceGroupName
  location: location
  tags: tags
}

output resourceGroupId string = deploymentResourceGroup.id
output resourceGroupNameOutput string = deploymentResourceGroup.name
output resourceGroupLocation string = deploymentResourceGroup.location
