# Sources

Verification date: **2026-12-01**. Every technical claim in this project traces to one of the sources below. No Azure APIs, features, or role names were invented.

| Source | Publisher | URL | Section | What it supports |
|---|---|---|---|---|
| Microsoft Cloud Security Benchmark | Microsoft Learn | https://learn.microsoft.com/security/benchmark/azure/introduction | Benchmark overview and control domains (IM, NS, LT, DP) | Control mappings used in every architecture and identity document |
| Azure landing zones — Cloud Adoption Framework | Microsoft Learn | https://learn.microsoft.com/azure/cloud-adoption-framework/ready/landing-zone/ | Landing zone design areas | Hub-and-spoke design in `architecture/landing-zone.md` |
| Microsoft Entra built-in roles | Microsoft Learn | https://learn.microsoft.com/entra/identity/role-based-access-control/permissions-reference | Built-in role list | Role names in `identity/rbac-least-privilege.md` (Reader, Contributor, Security Admin, User Access Administrator) |
| Azure built-in roles | Microsoft Learn | https://learn.microsoft.com/azure/role-based-access-control/built-in-roles | Built-in role list | Azure RBAC role names (Owner, Contributor, Reader, Network Contributor, Key Vault Secrets Officer, Storage Blob Data Reader, Log Analytics Reader) |
| Plan a Conditional Access deployment | Microsoft Learn | https://learn.microsoft.com/entra/identity/conditional-access/plan-conditional-access | Planning, report-only mode | Report-only-first rule and policy design in `identity/conditional-access.md` |
| Require MFA for all users (Conditional Access) | Microsoft Learn | https://learn.microsoft.com/entra/identity/conditional-access/howto-conditional-access-policy-all-users-mfa | Policy template | CA-01 design |
| Block legacy authentication | Microsoft Learn | https://learn.microsoft.com/entra/identity/conditional-access/block-legacy-authentication | Legacy auth clients | CA-03 design |
| Microsoft Authenticator number matching | Microsoft Learn | https://learn.microsoft.com/entra/identity/authentication/how-to-mfa-number-match | Number matching | MFA fatigue defence in `identity/mfa-enforcement.md` |
| Privileged Identity Management overview | Microsoft Learn | https://learn.microsoft.com/entra/id-governance/privileged-identity-management/pim-configure | PIM concepts, eligible vs active | `identity/pim.md` |
| Azure Policy definition structure | Microsoft Learn | https://learn.microsoft.com/azure/governance/policy/concepts/definition-structure | Policy JSON schema, effects | The three policy definitions in `policies/` |
| Diagnostic settings in Azure Monitor | Microsoft Learn | https://learn.microsoft.com/azure/azure-monitor/essentials/diagnostic-settings | Diagnostic settings | `monitoring/diagnostic-logging.md` |
| Microsoft Defender for Cloud overview | Microsoft Learn | https://learn.microsoft.com/azure/defender-for-cloud/defender-for-cloud-introduction | CSPM vs Defender plans | `monitoring/defender-for-cloud.md` |
| Azure Firewall documentation | Microsoft Learn | https://learn.microsoft.com/azure/firewall/overview | Firewall concepts | Hub firewall in the landing zone |
| Azure Bastion documentation | Microsoft Learn | https://learn.microsoft.com/azure/bastion/bastion-overview | Bastion concepts | Admin access design (no public RDP/SSH) |
| Network security groups | Microsoft Learn | https://learn.microsoft.com/azure/virtual-network/network-security-groups-overview | NSG rules, priority order | NSG tables in `architecture/network-segmentation.md` |
| Terraform AzureRM provider | HashiCorp | https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs | azurerm_storage_account, azurerm_log_analytics_workspace | `terraform/main.tf` resource arguments |
| Bicep documentation | Microsoft Learn | https://learn.microsoft.com/azure/azure-resource-manager/bicep/overview | Bicep language | `bicep/main.bicep` |
| CIS Microsoft Azure Foundations Benchmark v2.0 | Center for Internet Security | https://www.cisecurity.org/benchmark/azure | Benchmark controls | Control mappings in the assessment checklist |
| NIST SP 800-61 Rev. 3 — Incident Handling Guide | NIST | https://csrc.nist.gov/pubs/sp/800/61/r3/final | Incident handling phases | `architecture/incident-response.md` |
| NIST SP 800-53 Rev. 5 | NIST | https://csrc.nist.gov/pubs/sp/800/53/r5/upd1/final | AC-2, AC-6, IA-2, AU-2, SC-8 | Control mappings in identity and policy documents |
| RFC 1918 — Address Allocation for Private Internets | IETF | https://www.rfc-editor.org/rfc/rfc1918 | Section 3 | Example private ranges 10.0.0.0/16 and 10.1.0.0/16 |
| RFC 5737 — IPv4 Address Blocks Reserved for Documentation | IETF | https://www.rfc-editor.org/rfc/rfc5737 | Section 3 | Documentation IP range 203.0.113.0/24 used as the example trusted location |
