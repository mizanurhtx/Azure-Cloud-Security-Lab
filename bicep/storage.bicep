// Storage account module — deployed into the lab resource group by
// main.bicep (a subscription-scoped file cannot place a storage account
// directly; Bicep requires a module for cross-scope resources).
//
// Secure defaults, matching the Terraform example:
//  - TLS 1.2 minimum, HTTPS-only traffic
//  - public network access disabled; default network action Deny
//    (Azure services bypass, so diagnostics still flow)
//  - blob public access disabled
//  - blob versioning + 7-day soft delete for recovery
//
// LAB STATUS: EXAMPLE ONLY. NOT deployed. Validated with the standalone
// Bicep CLI 0.49.2 on 2026-12-01 (`bicep build` + `bicep lint` pass).

targetScope = 'resourceGroup'

@description('Azure region for lab resources.')
param location string

@description('Environment tag applied to all resources.')
param environment string

@description('Globally unique storage account name (3-24 lowercase letters and numbers).')
param storageAccountName string

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: storageAccountName
  location: location
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  properties: {
    minimumTlsVersion: 'TLS1_2'
    supportsHttpsTrafficOnly: true
    publicNetworkAccess: 'Disabled'
    allowBlobPublicAccess: false
    networkAcls: {
      defaultAction: 'Deny'
      bypass: 'AzureServices'
    }
  }
  tags: {
    environment: environment
    managed_by: 'bicep'
  }
}

resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2023-05-01' = {
  name: 'default'
  parent: storage
  properties: {
    isVersioningEnabled: true
    deleteRetentionPolicy: {
      enabled: true
      days: 7
    }
  }
}

output storageAccountName string = storage.name
