
targetScope = 'resourceGroup'

@description('Allowed Azure deployment regions')
param allowedLocations array = [
  'francecentral'
]

@description('Required environment tag')
param environmentTagValue string = 'dev'

// Microsoft built-in: Allowed locations
resource allowedLocationsPolicy 'Microsoft.Authorization/policyAssignments@2022-06-01' = {
  name: 'alz-allowed-locations'
  properties: {
    displayName: 'ALZ - Restrict allowed locations'
    description: 'Only allow resources in approved Azure regions.'
    policyDefinitionId: '/providers/Microsoft.Authorization/policyDefinitions/e56962a6-4747-49cd-b67b-bf8b01975c4c'
    parameters: {
      listOfAllowedLocations: {
        value: allowedLocations
      }
    }
    enforcementMode: 'Default'
  }
}

// Microsoft built-in: Require a tag and its value
resource requiredEnvironmentTagPolicy 'Microsoft.Authorization/policyAssignments@2022-06-01' = {
  name: 'alz-required-environment-tag'
  properties: {
    displayName: 'ALZ - Require environment tag'
    description: 'Require all supported resources to have Environment=dev.'
    policyDefinitionId: '/providers/Microsoft.Authorization/policyDefinitions/1e30110a-5ceb-460c-a204-c1c3969c6d62'
    parameters: {
      tagName: {
        value: 'Environment'
      }
      tagValue: {
        value: environmentTagValue
      }
    }
    enforcementMode: 'Default'
  }
}
