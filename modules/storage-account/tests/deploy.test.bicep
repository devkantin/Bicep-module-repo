targetScope = 'resourceGroup'

module sa '../main.bicep' = {
  name: 'test-sa-deploy'
  params: {
    name: take('stbiceptest${uniqueString(resourceGroup().id)}', 24)
    location: 'eastus'
    tags: { environment: 'test', module: 'storage-account' }
    skuName: 'Standard_LRS'
    kind: 'StorageV2'
    accessTier: 'Hot'
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
  }
}

output saId   string = sa.outputs.id
output saName string = sa.outputs.name
