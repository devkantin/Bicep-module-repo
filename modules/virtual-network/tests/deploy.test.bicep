targetScope = 'resourceGroup'

module vnet '../main.bicep' = {
  name: 'test-vnet-deploy'
  params: {
    name: 'vnet-bicep-module-test'
    location: 'eastus'
    tags: { environment: 'test', module: 'virtual-network' }
    addressPrefixes: ['10.99.0.0/16']
    subnets: [
      { name: 'subnet-app',  addressPrefix: '10.99.1.0/24' }
      { name: 'subnet-data', addressPrefix: '10.99.2.0/24' }
    ]
    enableDdosProtection: false
  }
}

output vnetId   string = vnet.outputs.id
output vnetName string = vnet.outputs.name
