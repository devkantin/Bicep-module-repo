@description('Key Vault name — 3–24 alphanumeric and hyphens')
param name string

@description('Azure region')
param location string = resourceGroup().location

@description('Resource tags')
param tags object = {}

@description('SKU')
@allowed(['standard', 'premium'])
param sku string = 'standard'

@description('Use RBAC for data plane authorization (recommended). Set false to use access policies.')
param enableRbacAuthorization bool = true

@description('Enable soft delete')
param enableSoftDelete bool = true

@description('Soft delete retention in days')
@minValue(7)
@maxValue(90)
param softDeleteRetentionInDays int = 7

@description('Enable purge protection — cannot be disabled once enabled')
param enablePurgeProtection bool = false

@description('Access policies — only applied when enableRbacAuthorization is false')
param accessPolicies array = []

@description('Network ACL default action')
@allowed(['Allow', 'Deny'])
param networkAclDefaultAction string = 'Allow'

resource kv 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: name
  location: location
  tags: tags
  properties: {
    sku: { family: 'A', name: sku }
    tenantId: subscription().tenantId
    enableRbacAuthorization: enableRbacAuthorization
    enableSoftDelete: enableSoftDelete
    softDeleteRetentionInDays: softDeleteRetentionInDays
    enablePurgeProtection: enablePurgeProtection ? true : null
    accessPolicies: enableRbacAuthorization ? [] : accessPolicies
    networkAcls: {
      defaultAction: networkAclDefaultAction
      bypass: 'AzureServices'
    }
  }
}

output id string = kv.id
output name string = kv.name
output uri string = kv.properties.vaultUri
