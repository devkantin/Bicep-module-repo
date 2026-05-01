targetScope = 'resourceGroup'

module kv '../main.bicep' = {
  name: 'test-kv-deploy'
  params: {
    name: take('kv-btest-${uniqueString(resourceGroup().id)}', 24)
    location: 'eastus'
    tags: { environment: 'test', module: 'key-vault' }
    sku: 'standard'
    enableRbacAuthorization: true
    enableSoftDelete: true
    softDeleteRetentionInDays: 7
    enablePurgeProtection: false
  }
}

output kvId   string = kv.outputs.id
output kvName string = kv.outputs.name
output kvUri  string = kv.outputs.uri
