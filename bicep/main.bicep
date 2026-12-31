// Compile only during validation. Any deployment requires a separate cost review.
targetScope = 'subscription'

@description('Azure region for lab resources.')
param location string = 'eastus2'

@description('Environment tag applied to all resources.')
param environment string = 'lab'

@description('Globally unique storage account name (3-24 lowercase letters and numbers).')
@minLength(3)
@maxLength(24)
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

module storage './storage.bicep' = {
  name: 'lab-storage'
  scope: labRg
  params: {
    location: location
    environment: environment
    storageAccountName: storageAccountName
  }
}

output resourceGroupName string = labRg.name
output deployedStorageAccountName string = storage.outputs.accountName
