using '../bicep/main.bicep'

param projectName = 'alz'
param environment = 'dev'
param location = 'westeurope'
param rgName = 'rg-alz-dev-we-01'
param identityName = 'uami-alz-dev-we-01'

param tags = {
  owner: 'cyberweles'
  project: '09_azure-identity-rbac-mi'
  environment: 'dev'
}

param vnetName = 'vnet-alz-dev-we-01'
param vnetAddressPrefix = '10.10.0.0/16'

param subnets = [
  {
    name: 'snet-01'
    addressPrefix: '10.10.1.0/24'
  }
  {
    name: 'snet-02'
    addressPrefix: '10.10.2.0/24'
  }
]

param nsgName = 'nsg-alz-dev-we-01'
param nsgSubnetName = 'snet-01'
param allowedSshSourceCidr = '80.187.74.177/32'
param policyAssignmentName = 'pa-required-tags-alz-dev'

param lawName = 'law-alz-dev-we-01'
param retentionInDays = 30
