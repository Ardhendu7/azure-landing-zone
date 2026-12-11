
targetScope = 'resourceGroup'

param environment string
param location string
param addressSpace string
param managementSubnetPrefix string
param workloadSubnetPrefix string
param identitySubnetPrefix string
param tags object

// Common inbound and outbound security rules
var baselineRules = [
  {
    name: 'DenyInternetInbound'
    properties: {
      priority: 1000
      direction: 'Inbound'
      access: 'Deny'
      protocol: '*'
      sourceAddressPrefix: 'Internet'
      sourcePortRange: '*'
      destinationAddressPrefix: '*'
      destinationPortRange: '*'
    }
  }
  {
    name: 'DenyInternetOutbound'
    properties: {
      priority: 4000
      direction: 'Outbound'
      access: 'Deny'
      protocol: '*'
      sourceAddressPrefix: '*'
      sourcePortRange: '*'
      destinationAddressPrefix: 'Internet'
      destinationPortRange: '*'
    }
  }
]

// Management NSG
resource managementNsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'nsg-alz-${environment}-management-weu-001'
  location: location
  tags: tags
  properties: {
    securityRules: baselineRules
  }
}

// Workload NSG
resource workloadNsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'nsg-alz-${environment}-workload-weu-001'
  location: location
  tags: tags
  properties: {
    securityRules: baselineRules
  }
}

resource identityNsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'nsg-alz-${environment}-identity-weu-001'
  location: location
  tags: tags
  properties: {
    securityRules: baselineRules
  }
}

// Virtual network
resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: 'vnet-alz-${environment}-weu-001'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        addressSpace
      ]
    }
    subnets: [
      {
        name: 'snet-management'
        properties: {
          addressPrefix: managementSubnetPrefix
          networkSecurityGroup: {
            id: managementNsg.id
          }
        }
      }
      {
        name: 'snet-workload'
        properties: {
          addressPrefix: workloadSubnetPrefix
          networkSecurityGroup: {
            id: workloadNsg.id
          }
        }
      }
      {
        name: 'snet-identity'
        properties: {
          addressPrefix: identitySubnetPrefix
          networkSecurityGroup: {
            id: identityNsg.id
          }
        }
      }
    ]
  }
}


output virtualNetworkName string = vnet.name
output managementNsgName string = managementNsg.name
output workloadNsgName string = workloadNsg.name
output identityNsgName string = identityNsg.name
