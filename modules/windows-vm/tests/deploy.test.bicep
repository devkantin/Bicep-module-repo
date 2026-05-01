targetScope = 'resourceGroup'

@secure()
param adminPassword string

resource testVnet 'Microsoft.Network/virtualNetworks@2023-09-01' = {
  name: 'vnet-win-vm-test'
  location: 'eastus'
  properties: {
    addressSpace: { addressPrefixes: ['10.97.0.0/16'] }
    subnets: [
      { name: 'default', properties: { addressPrefix: '10.97.0.0/24' } }
    ]
  }
}

module vm '../main.bicep' = {
  name: 'test-windows-vm-deploy'
  params: {
    name: 'vm-win-btest'
    location: 'eastus'
    tags: { environment: 'test', module: 'windows-vm' }
    adminUsername: 'testadmin'
    adminPassword: adminPassword
    vmSize: 'Standard_D2s_v3'
    subnetId: testVnet.properties.subnets[0].id
    windowsSku: '2022-datacenter-g2'
    osDiskSizeGB: 128
    osDiskType: 'Standard_LRS'
    enableManagedIdentity: true
  }
}

output vmName     string = vm.outputs.name
output privateIp  string = vm.outputs.privateIp
output principalId string = vm.outputs.principalId
