# Terraform example — secure lab resources
#
# LAB STATUS: EXAMPLE ONLY. This file has NOT been applied, and no Azure
# resources were created. It was validated with Terraform 1.9.8 on
# 2026-12-01 (`terraform fmt -check` clean, `terraform init -backend=false`
# + `terraform validate` passed) and with Checkov 3.4.14 (see
# docs/demonstrations/azure-validation.md for the findings and their
# dispositions) — validation, not deployment. Do NOT run
# `terraform apply` without explicit approval and a cost estimate.
#
# Verified against the AzureRM provider documentation on 2026-12-01.
# Provider and Terraform versions are constrained to tested ranges
# (azurerm ~> 4.0; Terraform >= 1.5.0, < 2.0.0), not exact pins.

terraform {
  required_version = ">= 1.5.0, < 2.0.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
  # No subscription_id is hardcoded here. Authenticate with `az login`
  # and set the subscription with `az account set`, or use the
  # ARM_SUBSCRIPTION_ID environment variable.
}

variable "location" {
  description = "Azure region for lab resources."
  type        = string
  default     = "eastus2"

  validation {
    condition     = contains(["eastus2", "centralus", "westus2"], var.location)
    error_message = "Lab deployments are limited to eastus2, centralus, or westus2."
  }
}

variable "environment" {
  description = "Environment tag applied to all resources."
  type        = string
  default     = "lab"
}

locals {
  common_tags = {
    environment = var.environment
    managed_by  = "terraform"
    purpose     = "security-lab"
  }
}

resource "azurerm_resource_group" "lab" {
  name     = "rg-security-lab"
  location = var.location
  tags     = local.common_tags
}

# Storage account with secure defaults:
#  - HTTPS-only traffic enforced
#  - TLS 1.2 minimum
#  - public network access disabled (private endpoint only — see below;
#    with public access off and no private endpoint the account would be
#    unreachable, so the endpoint is part of the example, not decoration)
#  - blob public access disabled (nested items cannot be made public)
#  - shared-key (account-key) auth disabled — Entra ID auth only
#  - SAS tokens expire after 90 days
#  - blob versioning + soft delete for recovery
#  - queue-service logging enabled (read/write/delete, 7-day retention)
resource "azurerm_storage_account" "lab" {
  name                     = "stseclabexample01"
  resource_group_name      = azurerm_resource_group.lab.name
  location                 = azurerm_resource_group.lab.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  public_network_access_enabled   = false
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false

  sas_policy {
    expiration_period = "90.00:00:00"
  }

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 7
    }
  }

  tags = local.common_tags
}

# Queue-service logging as a standalone resource: the inline
# `queue_properties` block is deprecated in azurerm 4.x and removed in v5.
resource "azurerm_storage_account_queue_properties" "lab" {
  storage_account_id = azurerm_storage_account.lab.id

  logging {
    delete                = true
    read                  = true
    write                 = true
    version               = "1.0"
    retention_policy_days = 7
  }
}

# Private networking for the storage account: a lab VNet with a dedicated
# private-endpoint subnet (10.1.4.0/24 — outside the documented web/app/data
# subnets 10.1.1-3.0/24), a private DNS zone for blob storage, and a private
# endpoint so blob traffic never traverses the public internet. This matches
# the network-segmentation design in architecture/network-segmentation.md.
resource "azurerm_virtual_network" "lab" {
  name                = "vnet-security-lab"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  address_space       = ["10.1.0.0/16"]
  tags                = local.common_tags
}

resource "azurerm_subnet" "private_endpoints" {
  name                 = "snet-private-endpoints"
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = ["10.1.4.0/24"]
}

# Deny-by-default NSG on the private-endpoint subnet, matching the
# network-segmentation design (every subnet gets an NSG). The explicit rule
# restates the platform default (deny all inbound from the internet) so the
# intent is visible in code, not just inherited from Azure's default rules.
resource "azurerm_network_security_group" "private_endpoints" {
  name                = "nsg-private-endpoints"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name

  security_rule {
    name                       = "deny-internet-inbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

  tags = local.common_tags
}

resource "azurerm_subnet_network_security_group_association" "private_endpoints" {
  subnet_id                 = azurerm_subnet.private_endpoints.id
  network_security_group_id = azurerm_network_security_group.private_endpoints.id
}

resource "azurerm_private_dns_zone" "blob" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = azurerm_resource_group.lab.name
  tags                = local.common_tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "lab" {
  name                  = "vnet-link-lab"
  resource_group_name   = azurerm_resource_group.lab.name
  private_dns_zone_name = azurerm_private_dns_zone.blob.name
  virtual_network_id    = azurerm_virtual_network.lab.id
}

resource "azurerm_private_endpoint" "storage_blob" {
  name                = "pe-storage-blob"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  subnet_id           = azurerm_subnet.private_endpoints.id

  private_service_connection {
    name                           = "psc-storage-blob"
    private_connection_resource_id = azurerm_storage_account.lab.id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "dns-group-blob"
    private_dns_zone_ids = [azurerm_private_dns_zone.blob.id]
  }

  tags = local.common_tags
}

# Log Analytics workspace: the central log destination for the lab.
resource "azurerm_log_analytics_workspace" "lab" {
  name                = "law-security-lab"
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  sku                 = "PerGB2018"
  retention_in_days   = 90

  tags = local.common_tags
}

output "resource_group_name" {
  value = azurerm_resource_group.lab.name
}

output "log_analytics_workspace_id" {
  value     = azurerm_log_analytics_workspace.lab.id
  sensitive = true
}
