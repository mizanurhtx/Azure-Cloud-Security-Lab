# Changelog

All notable changes to this project are documented here. Format follows Keep a Changelog.

## [1.1.0] - 2026-12-01

### Fixed

- **Bicep example failed `bicep build`.** The original single-file version set `scope: labRg` on the storage account resource, which Bicep rejects (BCP037/BCP139). Fixed by splitting the storage account into `bicep/storage.bicep` (resource-group scope), deployed from `main.bicep` as a module. Validated with the standalone Bicep CLI 0.49.2 (`bicep build` + `bicep lint` pass on both files).
- **Terraform storage account had no private endpoint.** `public_network_access_enabled = false` with no private endpoint meant the account was unreachable. Added a lab VNet, a dedicated private-endpoint subnet (10.1.4.0/24), a private DNS zone, and a private endpoint for blob storage (Checkov CKV2_AZURE_33).
- **Terraform storage hardening gaps (Checkov 3.4.14).** Blob public access now explicitly disabled (`allow_nested_items_to_be_public = false`, CKV_AZURE_190 / CKV2_AZURE_47); shared-key auth disabled (CKV2_AZURE_40); 90-day SAS expiry policy (CKV2_AZURE_41); queue-service logging added (CKV_AZURE_33); deny-by-default NSG added on the private-endpoint subnet (CKV2_AZURE_31).
- **Bicep storage parity gaps.** The module now sets `networkAcls.defaultAction: 'Deny'` (CKV_AZURE_35), blob versioning, and 7-day soft delete, matching the Terraform example.

### Changed

- Queue logging uses the standalone `azurerm_storage_account_queue_properties` resource instead of the inline `queue_properties` block, which is deprecated in azurerm 4.x (and removed in v5). `terraform validate` now passes with no warnings.
- CI now builds and lints the Bicep example with a pinned standalone Bicep CLI 0.49.2, so the BCP037/BCP139 defect cannot regress silently.
- Checkov 3.4.14 results: Terraform 38 passed / 3 failed; Bicep 5 passed / 2 failed. Remaining findings are accepted and documented in `docs/demonstrations/azure-validation.md` (LRS replication as a lab cost choice; customer-managed-key encryption deferred — needs a Key Vault; Checkov's queue-logging check cannot see the standalone resource; Bicep's naming-rule finding is a false positive on a parameter-supplied name).

## [1.0.0] - 2026-12-01

### Added

- Architecture documentation: landing zone, identity architecture, network segmentation, logging architecture, monitoring flow, cloud incident response — each with a Mermaid diagram and MCSB/CIS control mapping.
- Identity design: least-privilege RBAC (real built-in roles only), MFA enforcement, Conditional Access policy set (7 policies, design specifications), PIM design.
- Network security: hub-and-spoke topology with per-subnet NSG rule tables using RFC 1918 example ranges.
- Monitoring: diagnostic logging design and Defender for Cloud plan guide.
- Azure Policy: 3 audit-only definitions (valid JSON) plus a policy design document.
- Terraform example: resource group, storage account, and Log Analytics workspace with secure defaults; validation/deployment/cleanup guide.
- Bicep example: resource group + storage account with secure defaults.
- PowerShell: read-only security posture checklist script (`Get-AzSecurityPosture-Checklist.ps1`).
- Assessment: cloud security assessment checklist mapped to MCSB and CIS Benchmark v2.0.
