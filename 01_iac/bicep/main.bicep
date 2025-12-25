targetScope = 'subscription'

@description('Project short name, used in naming')
param projectName string

@description('Environment name, e.g. dev')
param environment string

@description('Deployment location (region)')
param location string

@description('Resource Group name')
param rgName string

@description('Common tags applied to resources')
param tags object

@description('VNet name')
param vnetName string

@description('VNet CIDR, e.g. 10.10.0.0/16')
param vnetAddressPrefix string

@description('Subnets: [{ name: ..., addressPrefix: ... }, ...]')
param subnets array

@description('Network Security Group (NSG) name')
param nsgName string

@description('Subnet name to associate with the NSG')
param nsgSubnetName string

@description('Allowed source CIDR for SSH (e.g. 203.0.113.10/32)')
param allowedSshSourceCidr string

@description('Policy assignment name (subscription scope)')
param policyAssignmentName string

@description('User Assigned Managed Identity name')
param identityName string

@description('Log Analytics Workspace name')
param lawName string

@description('Retencion in days for Log Analytics Workspace')
@minValue(30)
@maxValue(730)
param retentionInDays int = 30

module observability './modules/observability.bicep' = {
  name: 'obs-${projectName}-${environment}'
  scope: rg
  dependsOn: [
    network
  ]
  params: {
    location: location
    tags: tags
    lawName: lawName
    vnetName: vnetName
    nsgName: nsgName
    retentionInDays: retentionInDays
  }
}

// RG as resource (reliable ordering and usable scope object)
resource rg 'Microsoft.Resources/resourceGroups@2022-09-01' = {
  name: rgName
  location: location
  tags: tags
}

module network './modules/network.bicep' = {
  name: 'network-${projectName}-${environment}'
  scope: rg
  params: {
    location: location
    vnetName: vnetName
    vnetAddressPrefix: vnetAddressPrefix
    subnets: subnets
    tags: tags
    nsgName: nsgName
    nsgSubnetName: nsgSubnetName
    allowedSshSourceCidr: allowedSshSourceCidr
  }
}

module policy './modules/policy.bicep' = {
  name: 'policy-${projectName}-${environment}'
  params: {
    projectName: projectName
    environment: environment
    policyAssignmentName: policyAssignmentName
  }
}

// Project 09: Identity & RBAC
module identity './modules/identity.bicep' = {
  name: 'identity-${projectName}-${environment}'
  scope: rg
  params: {
    identityName: identityName
    location: location
    tags: tags
    vnetName: vnetName
  }
}


// Outputs
output resourceGroupName string = rg.name
output resourceGroupId string = rg.id

output vnetNameOut string = network.outputs.vnetName
output vnetIdOut string = network.outputs.vnetId
output subnetsOut array = network.outputs.subnets

output nsgNameOut string = network.outputs.nsgName
output nsgIdOut string = network.outputs.nsgId
output nsgAssociatedSubnetName string = network.outputs.nsgAssociatedSubnetName

output policyAssignmentId string = policy.outputs.assignmentId
output policyDefinitionId string = policy.outputs.policyDefinitionId

// Identity (Project 09)
output identityResourceId string = identity.outputs.identityResourceId
output identityPrincipalId string = identity.outputs.identityPrincipalId
output identityClientId string = identity.outputs.identityClientId

// Observability (Project 10)
output lawId string = observability.outputs.lawId
output lawName string = observability.outputs.lawNameOut
