targetScope = 'resourceGroup'

param sshPublicKey string

// Prerequisite VNet for the VM test — inline to keep tests self-contained
resource testVnet 'Microsoft.Network/virtualNetworks@2023-09-01' = {
  name: 'vnet-linux-vm-test'
  location: 'eastus'
  properties: {
    addressSpace: { addressPrefixes: ['10.98.0.0/16'] }
    subnets: [
      { name: 'default', properties: { addressPrefix: '10.98.0.0/24' } }
    ]
  }
}

module vm '../main.bicep' = {
  name: 'test-linux-vm-deploy'
  params: {
    name: 'vm-linux-btest'
    location: 'eastus'
    tags: { environment: 'test', module: 'linux-vm' }
    adminUsername: 'testadmin'
    sshPublicKey: sshPublicKey
    vmSize: 'Standard_B2s'
    subnetId: testVnet.properties.subnets[0].id
    osDiskSizeGB: 30
    osDiskType: 'Standard_LRS'
    enableManagedIdentity: true
  }
}

output vmName     string = vm.outputs.name
output privateIp  string = vm.outputs.privateIp
output principalId string = vm.outputs.principalId
