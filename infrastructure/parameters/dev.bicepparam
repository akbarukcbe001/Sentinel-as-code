
using '../main.bicep'

param resourceGroupMode = 'existing'
param workspaceResourceGroupName = 'rg-sentinel-poc-1'
param resourceGroupLocation = 'eastus'

param workspaceMode = 'existing'
param workspaceName = 'law-sentinel-poc-01'
param location = 'eastus'

param workspaceSku = 'PerGB2018'
param retentionInDays = 30
