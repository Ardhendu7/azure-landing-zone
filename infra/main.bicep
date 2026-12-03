
targetScope = 'subscription'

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

var commonTags = {
  Environment: environment
  Project: 'AzureLandingZone'
  ManagedBy: 'Bicep'
  CostCentre: 'Learning'
}

resource networkRg 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-alz-${environment}-network-weu-001'
  location: location
  tags: commonTags
}

module networking './modules/networking.bicep' = {
  name: 'networking-${environment}'
  scope: networkRg
  params: {
    environment: environment
    location: location
    addressSpace: addressSpace
    managementSubnetPrefix: managementSubnetPrefix
    workloadSubnetPrefix: workloadSubnetPrefix
    tags: commonTags
  }
}

output resourceGroupName string = networkRg.name
output virtualNetworkName string = networking.outputs.virtualNetworkName
output managementNsgName string = networking.outputs.managementNsgName
output workloadNsgName string = networking.outputs.workloadNsgName
