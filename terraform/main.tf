# Terraform example — secure lab resources
#
# LAB STATUS: EXAMPLE ONLY. This file has NOT been applied, and no Azure
# resources were created. It was validated with Terraform 1.9.8 on
# 2026-12-01 (`terraform fmt -check` clean, `terraform init -backend=false`
# + `terraform validate` passed) — validation, not deployment. Do NOT run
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
#  - public network access disabled (private endpoints only)
#  - blob versioning + soft delete for recovery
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

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 7
    }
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
