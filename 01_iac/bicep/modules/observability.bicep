// modules/observability.bicep
// Creates:
// - Log Analytics Workspace (same RG)
// - Diagnostic Settings for selected resources (VNet, NSG)

targetScope = 'resourceGroup'

@description('Location for the workspace/resources')
param location string

@description('Common tags applied to resources')
param tags object

@description('Log Analytics workspace name')
param lawName string

@description('Existing VNet resource ID')
param vnetName string

@description('Existing NSG resource ID')
param nsgName string

@description('Retention in days (workspace)')
@minValue(30)
@maxValue(730)
param retentionInDays int = 30

// Existing resources
resource vnet 'Microsoft.Network/virtualNetworks@2023-11-01' existing = {
  name: vnetName
}

resource nsg 'Microsoft.Network/networkSecurityGroups@2023-11-01' existing = {
  name: nsgName
}

// Log Analytics Workspace
resource law 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: lawName
  location: location
  tags: tags
  properties: {
    retentionInDays: retentionInDays
    sku: {
      name: 'PerGB2018'
    }
    features: {
      enableLogAccessUsingOnlyResourcePermissions: true
    }
  }
}

// Diagnostic Settings: VNet -> LAW
resource diagVnet 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'ds-vnet'
  scope: vnet
  properties: {
    workspaceId: law.id
    logs: [
      {
        categoryGroup: 'allLogs'
        enabled: true
      }
    ]
  }
}

// Diagnostic Settings: NSG -> LAW
resource diagNsg 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'ds-nsg'
  scope: nsg
  properties: {
    workspaceId: law.id
    logs: [
      {
        categoryGroup: 'allLogs'
        enabled: true
      }
    ]
  }
}

output lawId string = law.id
output lawNameOut string = law.name
output diagVnetName string = diagVnet.name
output diagNsgName string = diagNsg.name
