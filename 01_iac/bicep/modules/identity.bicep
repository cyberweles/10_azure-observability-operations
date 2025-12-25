// modules/identity.bicep
// Creates:
// - User Assigned Managed Identity (UAMI)
// - RBAC assignments:
//   * Reader on RG scope (least privilege baseline)
//   * Network Contributor on VNet scope (narrower than RG)

targetScope = 'resourceGroup'

@description('Name of the User Assigned Managed Identity')
param identityName string

@description('Location for the identity (usually same as RG)')
param location string

@description('Common tags applied to taggable resources')
param tags object

@description('Existing VNet name (created by network module)')
param vnetName string


// Built-in Role Definition IDs (GUIDs are stable)
var roleReaderId = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', 'acdd72a7-3385-48ef-bd42-f606fba81ae7') // Reader
var roleNetworkContributorId = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '4d97b98b-1d4f-4787-a291-c67834d212e7') // Network Contributor


// Create UAMI
resource uami 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: identityName
  location: location
  tags: tags
}


// Existing VNet (same RG scope)
resource vnet 'Microsoft.Network/virtualNetworks@2023-11-01' existing = {
  name: vnetName
}


// RBAC: Reader on Resource Group scope
resource raReaderOnRg 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(resourceGroup().id, uami.name, 'Reader')
  scope: resourceGroup()
  properties: {
    roleDefinitionId: roleReaderId
    principalId: uami.properties.principalId
    principalType: 'ServicePrincipal'
  }
}


// RBAC: Network Contributor on VNet scope (narrow scope)
resource raNetContribOnVnet 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(vnet.id, uami.name, 'NetworkContributor')
  scope: vnet
  properties: {
    roleDefinitionId: roleNetworkContributorId
    principalId: uami.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

output identityResourceId string = uami.id
output identityPrincipalId string = uami.properties.principalId
output identityClientId string = uami.properties.clientId
