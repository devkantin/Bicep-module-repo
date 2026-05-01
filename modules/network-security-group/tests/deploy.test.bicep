targetScope = 'resourceGroup'

module nsg '../main.bicep' = {
  name: 'test-nsg-deploy'
  params: {
    name: 'nsg-bicep-module-test'
    location: 'eastus'
    tags: { environment: 'test', module: 'network-security-group' }
    securityRules: [
      {
        name: 'allow-https'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourceAddressPrefix: '*'
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '443'
          description: 'Allow HTTPS'
        }
      }
      {
        name: 'allow-ssh-vnet'
        properties: {
          priority: 200
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '22'
          description: 'Allow SSH from VNet only'
        }
      }
      {
        name: 'deny-all-inbound'
        properties: {
          priority: 4000
          direction: 'Inbound'
          access: 'Deny'
          protocol: '*'
          sourceAddressPrefix: '*'
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '*'
          description: 'Deny all other inbound'
        }
      }
    ]
  }
}

output nsgId   string = nsg.outputs.id
output nsgName string = nsg.outputs.name
