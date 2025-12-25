targetScope = 'resourceGroup'

@description('Deployment location (region)')
param location string

@description('VNet name')
param vnetName string

@description('VNet CIDR, e.g. 10.10.0.0/16')
param vnetAddressPrefix string

@description('Subnets: [{ name: ..., addressPrefix: ... }, ...]')
param subnets array

@description('Tags applied to network resources')
param tags object

@description('Network Security Group (NSG) name')
param nsgName string

@description('Subnet name to associate with the NSG')
param nsgSubnetName string

@description('Allowed source CIDR for SSH (e.g. 203.0.113.10/32)')
param allowedSshSourceCidr string

resource nsg 'Microsoft.Network/networkSecurityGroups@2023-11-01' = {
  name: nsgName
  location: location
  tags: tags
  properties: {
    securityRules: [
      {
        name: 'Allow-SSH-From-My-IP'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '22'
          sourceAddressPrefix: allowedSshSourceCidr
          destinationAddressPrefix: '*'
        }
      }
    ]
  }
}

resource vnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: vnetName
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        vnetAddressPrefix
      ]
    }
    subnets: [
      for s in subnets: {
        name: s.name
        properties: {
          addressPrefix: s.addressPrefix
          networkSecurityGroup: (s.name == nsgSubnetName) ? {
            id: nsg.id
          } : null
        }
      }
    ]
  }
}

// Outputs
output vnetName string = vnet.name
output vnetId string = vnet.id

output subnets array = [
  for s in subnets: {
    name: s.name
    id: resourceId('Microsoft.Network/virtualNetworks/subnets', vnet.name, s.name)
  }
]

output nsgName string = nsg.name
output nsgId string = nsg.id
output nsgAssociatedSubnetName string = nsgSubnetName
