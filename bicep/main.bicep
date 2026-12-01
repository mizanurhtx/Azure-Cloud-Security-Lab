// Bicep example — resource group + storage account with secure defaults.
//
// LAB STATUS: EXAMPLE ONLY. This file has NOT been deployed. Bicep and the
// Azure CLI are not installed in this environment, so validate with
// `az bicep build` on a machine with the Azure CLI installed before any use.
// Do NOT deploy without explicit approval and a cost estimate.
//
// Verified against Microsoft Learn Bicep documentation on 2026-12-01.

targetScope = 'subscription'

@description('Azure region for lab resources.')
param location string = 'eastus2'

@description('Environment tag applied to all resources.')
param environment string = 'lab'

@description('Globally unique storage account name (3-24 lowercase letters and numbers).')
param storageAccountName string = 'stseclabexample01'

resource labRg 'Microsoft.Resources/resourceGroups@2023-07-01' = {
  name: 'rg-security-lab'
  location: location
  tags: {
    environment: environment
    managed_by: 'bicep'
    purpose: 'security-lab'
  }
}

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: storageAccountName
  location: location
  scope: labRg
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  properties: {
    minimumTlsVersion: 'TLS1_2'
    supportsHttpsTrafficOnly: true
    publicNetworkAccess: 'Disabled'
    allowBlobPublicAccess: false
  }
  tags: {
    environment: environment
    managed_by: 'bicep'
  }
}

output resourceGroupName string = labRg.name
output storageAccountName string = storage.name
