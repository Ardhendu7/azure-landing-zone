
using './main.bicep'

param environment = 'dev'
param location = 'francecentral'

param addressSpace = '10.20.0.0/16'
param managementSubnetPrefix = '10.20.1.0/24'
param workloadSubnetPrefix = '10.20.2.0/24'
param identitySubnetPrefix = '10.20.3.0/24'
param keyVaultName = 'kv-alz-dev-weu-001'
// PR validation test
