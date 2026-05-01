targetScope = 'resourceGroup'

module app '../main.bicep' = {
  name: 'test-app-service-deploy'
  params: {
    planName: 'asp-bicep-module-test'
    appName: take('app-btest-${uniqueString(resourceGroup().id)}', 60)
    location: 'eastus'
    tags: { environment: 'test', module: 'app-service' }
    planSku: 'B1'
    workerCount: 1
    linuxFxVersion: 'DOTNET|8.0'
    httpsOnly: true
    minTlsVersion: '1.2'
    enableManagedIdentity: true
    appSettings: [
      { name: 'ENVIRONMENT', value: 'test' }
    ]
  }
}

output planId          string = app.outputs.planId
output appId           string = app.outputs.appId
output appName         string = app.outputs.appName
output defaultHostname string = app.outputs.defaultHostname
