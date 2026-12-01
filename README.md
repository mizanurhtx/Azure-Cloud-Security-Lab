# Azure and Entra ID Cloud Security Lab

A design-and-validation laboratory for secure Microsoft Azure architecture, Entra ID identity security, cloud monitoring, and security configuration assessment — built to be usable **without access to an enterprise Azure tenant and without spending anything**.

## 1. Overview

This repository documents a complete small-scale secure Azure landing zone: hub-and-spoke networking, least-privilege RBAC, MFA and Conditional Access, Privileged Identity Management, diagnostic logging, Defender for Cloud, audit-only Azure Policy, and Terraform/Bicep examples with secure defaults. Everything is design plus static validation. **No Azure resources were deployed and no tenant was accessed.**

## 2. Problem Statement

Cloud breaches are usually configuration breaches: standing admin rights, MFA missing, public storage, no logging. This lab teaches the controls that prevent those failures, in a form that can be read, reviewed, and statically validated for free.

## 3. Objectives

- Design a secure Azure landing zone following the Cloud Adoption Framework.
- Document Entra ID identity security end to end (RBAC, MFA, Conditional Access, PIM).
- Document network segmentation with concrete NSG rule tables.
- Document logging, monitoring, and Defender for Cloud usage.
- Provide audit-only Azure Policy definitions and secure IaC examples.
- Provide a repeatable cloud security assessment checklist.

## 4. Key Features

- 6 architecture documents with Mermaid diagrams and control mappings (MCSB / CIS).
- 4 identity design documents using only real built-in role names and real policy concepts.
- 3 Azure Policy definitions (valid JSON, audit effect only).
- Terraform example (resource group, storage, Log Analytics) with secure defaults.
- Bicep example (resource group + storage).
- Read-only PowerShell posture-checklist script.
- Assessment checklist mapped to MCSB and CIS.

## 5. Technical Architecture

```mermaid
flowchart TB
    ENTRA[Microsoft Entra ID<br/>MFA + Conditional Access + PIM]
    HUB[Hub VNet 10.0.0.0/16<br/>Firewall + Bastion]
    SPOKE[Workload VNet 10.1.0.0/16<br/>Web / App / Data subnets]
    LAW[Log Analytics Workspace]
    DFC[Defender for Cloud]
    ENTRA --> HUB
    HUB --> SPOKE
    ENTRA --> LAW
    HUB --> LAW
    SPOKE --> LAW
    DFC --> LAW
```

Full diagrams are in `architecture/`. The diagrams are embedded in each document in `diagrams/` (Mermaid source lives in the architecture docs).

## 6. Technology Stack

- Microsoft Azure (design only — nothing deployed)
- Microsoft Entra ID (MFA, Conditional Access, PIM)
- Microsoft Defender for Cloud (foundational CSPM)
- Azure Policy (audit effect)
- Terraform ~> 4.0 AzureRM provider, Terraform >= 1.5
- Bicep
- Azure PowerShell (Az module) — read-only script

## 7. Repository Structure

```text
Azure-Cloud-Security-Lab/
├── architecture/     landing zone, identity, network, logging, monitoring, IR
├── identity/         RBAC, MFA, Conditional Access, PIM
├── network-security/ segmentation summary + checklist
├── monitoring/       diagnostic logging, Defender for Cloud
├── policies/         3 audit-only Azure Policy definitions + design doc
├── terraform/        main.tf + validation/deployment/cleanup guide
├── bicep/            main.bicep example
├── powershell/       Get-AzSecurityPosture-Checklist.ps1 (read-only)
├── assessments/      cloud security assessment checklist
├── diagrams/         Mermaid diagrams (embedded in architecture docs)
├── README.md  SOURCES.md  TESTING.md  CHANGELOG.md  SECURITY.md
└── LICENSE
```

## 8. Installation Instructions

There is nothing to install to read the lab. To validate the IaC examples on Windows:

```powershell
# Terraform (https://developer.hashicorp.com/terraform/install)
choco install terraform
# or: winget install HashiCorp.Terraform

# Azure CLI (for Bicep validation)
winget install Microsoft.AzureCLI

# Azure PowerShell (for the checklist script)
Install-Module Az -Scope CurrentUser
```

## 9. Configuration Instructions

No tenant IDs, subscription IDs, credentials, or secrets appear anywhere in this repository — placeholders such as `<subscription-id>` are used. To use the designs in a real tenant:

1. Replace placeholders with your own values.
2. Run every Conditional Access policy in report-only mode for 7 days first.
3. Keep the Azure Policies at audit effect until you have reviewed findings.
4. Estimate cost with the [Azure Pricing Calculator](https://azure.microsoft.com/pricing/calculator/) before deploying anything.

## 10. Usage Examples

Validate the Terraform example (Windows, Terraform installed):

```powershell
cd terraform
terraform fmt -check -diff
terraform init
terraform validate
terraform plan
```

Validate the Bicep example:

```powershell
az bicep build --file ../bicep/main.bicep
```

Run the posture checklist against a subscription you own (read-only):

```powershell
.\powershell\Get-AzSecurityPosture-Checklist.ps1 -SubscriptionId <subscription-id>
```

## 11. Screenshots or Diagrams

Architecture diagrams are Mermaid diagrams embedded in `architecture/` — they render on GitHub. No screenshots of a live Azure portal are included because no tenant was accessed; fabricating portal screenshots would misrepresent the lab.

## 12. Testing Instructions

See [TESTING.md](TESTING.md). Summary: all 3 policy JSON files parse; Terraform/Bicep were **not** executed (Terraform and Azure CLI are not installed in this environment) — the files are labelled as examples requiring `terraform validate` / `az bicep build` on Windows. The PowerShell script was syntax-checked by hand, not executed (no Azure subscription in this environment).

## 13. Security Considerations

- No real tenant, subscription, or credential data anywhere in the repository.
- Policies are audit-only — they cannot block or change resources.
- IaC defaults are secure: TLS 1.2 minimum, HTTPS-only storage, public network access disabled, blob public access disabled.
- Break-glass accounts are excluded from Conditional Access by design and must be monitored, not forgotten.
- See [SECURITY.md](SECURITY.md).

## 14. Known Limitations

- **Nothing was deployed.** The designs are unproven against a live tenant; deployment may surface issues (e.g. storage account name uniqueness, policy evaluation delays).
- Terraform/Bicep examples were not executed — syntax was reviewed against documentation, not validated by the tools.
- The PowerShell checklist script was not run against a real subscription.
- Defender for Cloud paid plans are described, not enabled; costs are not quoted here — check current pricing before enabling.
- The lab is single-region and single-tenant; multi-region, hybrid, and multi-cloud designs are out of scope.

## 15. Future Development Roadmap

- Deploy the Terraform example to a personal pay-as-you-go subscription (with approval) and record real `terraform plan` / `validate` output.
- Add a Sentinel workbook example for the KQL queries in the logging architecture.
- Add a Conditional Access report-only results review template.
- Extend the assessment checklist with Defender for Servers findings.

## 16. References

See [SOURCES.md](SOURCES.md) — Microsoft Learn, Microsoft Cloud Security Benchmark, CIS Azure Foundations Benchmark v2.0, NIST SP 800-61 Rev. 3, NIST SP 800-53 Rev. 5.

## 17. License Information

MIT License — see [LICENSE](LICENSE).

## 18. Status

| Area | Status |
|---|---|
| Architecture documentation | Implemented (documentation only) |
| Identity design | Implemented (documentation only) |
| Azure Policy definitions | Implemented — JSON validated 2026-12-01 |
| Terraform example | Implemented — not executed; needs `terraform validate` on Windows |
| Bicep example | Implemented — not executed; needs `az bicep build` |
| PowerShell checklist | Implemented — not executed; needs Az module + subscription |
| Deployment | Planned — requires explicit approval and cost estimate |
