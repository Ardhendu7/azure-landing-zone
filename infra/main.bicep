
targetScope = 'resourceGroup'

@description('Deployment environment')
@allowed([
  'dev'
])
param environment string = 'dev'

@description('Azure deployment region')
param location string = 'francecentral'

@description('Virtual network address space')
param addressSpace string = '10.20.0.0/16'

@description('Management subnet prefix')
param managementSubnetPrefix string = '10.20.1.0/24'

@description('Workload subnet prefix')
param workloadSubnetPrefix string = '10.20.2.0/24'

@description('Identity lab subnet prefix')
param identitySubnetPrefix string = '10.20.3.0/24'

@description('Globally unique Azure Key Vault name')
param keyVaultName string

var commonTags = {
  Environment: environment
  Project: 'AzureLandingZone'
  ManagedBy: 'Bicep'
  CostCentre: 'Learning'
}

module networking './modules/networking.bicep' = {
  name: 'networking-${environment}'
  params: {
    environment: environment
    location: location
    addressSpace: addressSpace
    managementSubnetPrefix: managementSubnetPrefix
    workloadSubnetPrefix: workloadSubnetPrefix
    identitySubnetPrefix: identitySubnetPrefix
    tags: commonTags
  }
}

module keyVault './modules/key-vault.bicep' = {
  name: 'key-vault-${environment}'
  params: {
    keyVaultName: keyVaultName
    location: location
    tags: commonTags
  }
}


output virtualNetworkName string = networking.outputs.virtualNetworkName
output managementNsgName string = networking.outputs.managementNsgName
output workloadNsgName string = networking.outputs.workloadNsgName
output identityNsgName string = networking.outputs.identityNsgName
output keyVaultName string = keyVault.outputs.keyVaultName
