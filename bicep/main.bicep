// Bicep example — resource group + storage account with secure defaults.
//
// LAB STATUS: EXAMPLE ONLY. This file has NOT been deployed. Validated with
// the standalone Bicep CLI 0.49.2 on 2026-12-01 (`bicep build` +
// `bicep lint` pass — see docs/demonstrations/azure-validation.md). No Azure
// CLI or subscription was used; validation is static only. Do NOT deploy
// without explicit approval and a cost estimate.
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

// The storage account lives in the resource group, so it is deployed via a
// module: a subscription-scoped file cannot set `scope` on a storage
// account resource directly (BCP037/BCP139 — the original single-file
// version failed `bicep build` for exactly this reason).
module storage './storage.bicep' = {
  name: 'storageDeploy'
  scope: labRg
  params: {
    location: location
    environment: environment
    storageAccountName: storageAccountName
  }
}

output resourceGroupName string = labRg.name
output storageAccountName string = storage.outputs.storageAccountName
