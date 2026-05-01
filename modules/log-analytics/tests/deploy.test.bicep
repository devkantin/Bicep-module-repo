targetScope = 'resourceGroup'

module law '../main.bicep' = {
  name: 'test-log-analytics-deploy'
  params: {
    name: 'law-bicep-module-test'
    location: 'eastus'
    tags: { environment: 'test', module: 'log-analytics' }
    retentionInDays: 30
    dailyQuotaGb: 1
    sku: 'PerGB2018'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

output workspaceId string = law.outputs.workspaceId
output lawName     string = law.outputs.name
