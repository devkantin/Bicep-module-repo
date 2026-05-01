@description('VM name — max 15 characters for Windows NetBIOS')
@maxLength(15)
param name string

@description('Azure region')
param location string = resourceGroup().location

@description('Resource tags')
param tags object = {}

@description('VM size')
param vmSize string = 'Standard_D2s_v3'

@description('Admin username')
param adminUsername string

@description('Admin password')
@secure()
param adminPassword string

@description('Subnet ID to attach the NIC')
param subnetId string

@description('OS disk size in GB')
param osDiskSizeGB int = 128

@description('OS disk storage type')
@allowed(['Premium_LRS', 'StandardSSD_LRS', 'Standard_LRS'])
param osDiskType string = 'Premium_LRS'

@description('Windows Server image SKU')
@allowed(['2019-datacenter-g2', '2022-datacenter-g2', '2022-datacenter-azure-edition'])
param windowsSku string = '2022-datacenter-g2'

@description('Enable system-assigned managed identity')
param enableManagedIdentity bool = false

@description('Enable automatic Windows updates')
param enableAutomaticUpdates bool = true

resource nic 'Microsoft.Network/networkInterfaces@2023-09-01' = {
  name: '${name}-nic'
  location: location
  tags: tags
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: { id: subnetId }
        }
      }
    ]
  }
}

resource vm 'Microsoft.Compute/virtualMachines@2023-09-01' = {
  name: name
  location: location
  tags: tags
  identity: enableManagedIdentity ? { type: 'SystemAssigned' } : { type: 'None' }
  properties: {
    hardwareProfile: { vmSize: vmSize }
    osProfile: {
      computerName: name
      adminUsername: adminUsername
      adminPassword: adminPassword
      windowsConfiguration: {
        enableAutomaticUpdates: enableAutomaticUpdates
        patchSettings: { patchMode: 'AutomaticByOS' }
      }
    }
    storageProfile: {
      imageReference: {
        publisher: 'MicrosoftWindowsServer'
        offer: 'WindowsServer'
        sku: windowsSku
        version: 'latest'
      }
      osDisk: {
        createOption: 'FromImage'
        managedDisk: { storageAccountType: osDiskType }
        diskSizeGB: osDiskSizeGB
        deleteOption: 'Delete'
      }
    }
    networkProfile: {
      networkInterfaces: [
        { id: nic.id, properties: { deleteOption: 'Delete' } }
      ]
    }
    diagnosticsProfile: {
      bootDiagnostics: { enabled: true }
    }
  }
}

output id string = vm.id
output name string = vm.name
output privateIp string = nic.properties.ipConfigurations[0].properties.privateIPAddress
output principalId string = enableManagedIdentity ? vm.identity.principalId : ''
