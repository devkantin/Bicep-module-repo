@description('NSG name')
param name string

@description('Azure region')
param location string = resourceGroup().location

@description('Resource tags')
param tags object = {}

@description('Security rules — each item matches Microsoft.Network/networkSecurityGroups/securityRules properties')
param securityRules array = []

resource nsg 'Microsoft.Network/networkSecurityGroups@2023-09-01' = {
  name: name
  location: location
  tags: tags
  properties: {
    securityRules: securityRules
  }
}

output id string = nsg.id
output name string = nsg.name
output rules array = [for (rule, i) in securityRules: {
  name: nsg.properties.securityRules[i].name
  priority: nsg.properties.securityRules[i].properties.priority
  access: nsg.properties.securityRules[i].properties.access
}]
