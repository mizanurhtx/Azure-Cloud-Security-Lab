# Changelog

All notable changes to this project are documented here. Format follows Keep a Changelog.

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
