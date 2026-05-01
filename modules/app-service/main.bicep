@description('App Service Plan name')
param planName string

@description('Web App name — must be globally unique')
param appName string

@description('Azure region')
param location string = resourceGroup().location

@description('Resource tags')
param tags object = {}

@description('App Service Plan SKU')
@allowed(['F1', 'B1', 'B2', 'B3', 'S1', 'S2', 'S3', 'P1v3', 'P2v3', 'P3v3'])
param planSku string = 'B1'

@description('Number of workers')
@minValue(1)
param workerCount int = 1

@description('Runtime stack — e.g. DOTNET|8.0, NODE|20-lts, PYTHON|3.12, JAVA|17-java17')
param linuxFxVersion string = 'DOTNET|8.0'

@description('Enable system-assigned managed identity')
param enableManagedIdentity bool = false

@description('Always On — not available on F1')
param alwaysOn bool = planSku != 'F1'

@description('HTTPS only')
param httpsOnly bool = true

@description('Minimum TLS version')
@allowed(['1.0', '1.1', '1.2'])
param minTlsVersion string = '1.2'

@description('App settings key-value pairs')
param appSettings array = []

resource plan 'Microsoft.Web/serverfarms@2023-01-01' = {
  name: planName
  location: location
  tags: tags
  kind: 'linux'
  sku: {
    name: planSku
  }
  properties: {
    reserved: true
    numberOfWorkers: workerCount
  }
}

resource app 'Microsoft.Web/sites@2023-01-01' = {
  name: appName
  location: location
  tags: tags
  kind: 'app,linux'
  identity: enableManagedIdentity ? { type: 'SystemAssigned' } : { type: 'None' }
  properties: {
    serverFarmId: plan.id
    httpsOnly: httpsOnly
    siteConfig: {
      linuxFxVersion: linuxFxVersion
      alwaysOn: alwaysOn
      minTlsVersion: minTlsVersion
      http20Enabled: true
      appSettings: appSettings
    }
  }
}

output planId string = plan.id
output planName string = plan.name
output appId string = app.id
output appName string = app.name
output defaultHostname string = app.properties.defaultHostName
output principalId string = enableManagedIdentity ? app.identity.principalId : ''
