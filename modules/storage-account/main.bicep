@description('Storage account name — 3–24 lowercase alphanumeric')
param name string

@description('Azure region')
param location string = resourceGroup().location

@description('Resource tags')
param tags object = {}

@description('SKU')
@allowed(['Standard_LRS', 'Standard_GRS', 'Standard_RAGRS', 'Standard_ZRS', 'Premium_LRS', 'Premium_ZRS'])
param skuName string = 'Standard_LRS'

@description('Account kind')
@allowed(['StorageV2', 'BlobStorage', 'FileStorage', 'BlockBlobStorage'])
param kind string = 'StorageV2'

@description('Access tier (StorageV2 and BlobStorage only)')
@allowed(['Hot', 'Cool'])
param accessTier string = 'Hot'

@description('Minimum TLS version')
@allowed(['TLS1_2'])
param minimumTlsVersion string = 'TLS1_2'

@description('Allow blob public access')
param allowBlobPublicAccess bool = false

@description('Enable hierarchical namespace (Data Lake Gen2)')
param isHnsEnabled bool = false

@description('Enable large file shares')
param largeFileSharesState string = 'Disabled'

resource sa 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: name
  location: location
  tags: tags
  kind: kind
  sku: { name: skuName }
  properties: {
    accessTier: accessTier
    minimumTlsVersion: minimumTlsVersion
    supportsHttpsTrafficOnly: true
    allowBlobPublicAccess: allowBlobPublicAccess
    isHnsEnabled: isHnsEnabled
    largeFileSharesState: largeFileSharesState
  }
}

output id string = sa.id
output name string = sa.name
output primaryEndpoints object = sa.properties.primaryEndpoints
