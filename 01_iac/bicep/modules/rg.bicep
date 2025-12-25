targetScope = 'subscription'

@description('Resource Group name')
param rgName string

@description('Azure region')
param location string

@description('Tags applied to the resource group')
param tags object

resource rg 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: rgName
  location: location
  tags: tags
}

output rgName string = rg.name
output rgId string = rg.id
