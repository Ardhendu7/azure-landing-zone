
targetScope = 'resourceGroup'

@description('Globally unique Key Vault name')
@minLength(3)
@maxLength(24)
param keyVaultName string

@description('Azure deployment region')
param location string

@description('Resource tags')
param tags object

resource keyVault 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: keyVaultName
  location: location
  tags: tags
  properties: {
    tenantId: subscription().tenantId

    sku: {
      family: 'A'
      name: 'standard'
    }

    enableRbacAuthorization: true
    enablePurgeProtection: true
    softDeleteRetentionInDays: 90

    // Public network access is enabled, but public
    // data-plane traffic is denied by the firewall.
    // Private Endpoint connectivity will be configured
    // in Milestone 7.
    publicNetworkAccess: 'Enabled'

    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Deny'
    }
  }
}

output keyVaultName string = keyVault.name
output keyVaultId string = keyVault.id
output keyVaultUri string = keyVault.properties.vaultUri
