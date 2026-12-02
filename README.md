# Azure and Entra ID Cloud Security Lab

[![CI](https://github.com/mizanurhtx/Azure-Cloud-Security-Lab/actions/workflows/ci.yml/badge.svg)](https://github.com/mizanurhtx/Azure-Cloud-Security-Lab/actions/workflows/ci.yml)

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
- Terraform example (resource group, storage, Log Analytics, VNet, private endpoint) with secure defaults.
- Bicep example (resource group + storage via a module).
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

![High-level Azure lab architecture](docs/images/architecture.png)

*Rendered from the Mermaid diagram above — Entra ID, hub/spoke VNets, Log Analytics, and Defender for Cloud. Design only; nothing was deployed.*

Full diagrams are in `architecture/` — each document embeds its own Mermaid diagram (see `diagrams/README.md` for the index).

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
├── tools/            policy_validate.py (strict definition checks + pytest) and validate.py (CI parse check)
├── tests/            test_policy_validate.py
├── requirements-dev.txt   # pytest (dev only)
├── terraform/        main.tf + validation/deployment/cleanup guide
├── bicep/            main.bicep + storage.bicep module
├── powershell/       Get-AzSecurityPosture-Checklist.ps1 (read-only)
├── assessments/      cloud security assessment checklist
├── diagrams/         Mermaid diagrams (embedded in architecture docs)
├── docs/demonstrations/  validation evidence (azure-validation.md)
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
terraform init -backend=false
terraform validate
# terraform plan needs Azure credentials and a subscription (az login first);
# it shows what would be created. Do not run apply without approval.
terraform plan
```

Validate the Bicep example (standalone Bicep CLI — no Azure CLI needed):

```bash
curl -sSL -o /tmp/bicep https://github.com/Azure/bicep/releases/download/v0.49.2/bicep-linux-x64
chmod +x /tmp/bicep
/tmp/bicep build bicep/main.bicep --outdir /tmp/bicep-out
/tmp/bicep lint bicep/main.bicep
```

Or with the Azure CLI: `az bicep build --file bicep/main.bicep`.

Run the posture checklist against a subscription you own (read-only):

```powershell
.\powershell\Get-AzSecurityPosture-Checklist.ps1 -SubscriptionId <subscription-id>
```

## 11. Screenshots or Diagrams

Architecture diagrams are Mermaid diagrams embedded in `architecture/` — they render on GitHub. The high-level architecture diagram from §5 is also rendered as a static image at `docs/images/architecture.png`, and the validator/test output at `docs/images/tests.png`. No screenshots of a live Azure portal are included because no tenant was accessed; fabricating portal screenshots would misrepresent the lab.

### Landing zone — hub and spoke in detail

```mermaid
flowchart TB
    subgraph MG [Management group: lab-mg]
        SUBH[Subscription: hub-connectivity]
        SUBW[Subscription: workload]
    end
    subgraph HUB [Hub VNet 10.0.0.0/16]
        FW[Azure Firewall<br/>All spoke egress inspected]
        BAS[Azure Bastion<br/>No public RDP/SSH]
        DNS[Private DNS zones]
    end
    subgraph SPOKE [Workload VNet 10.1.0.0/16]
        WEB[Web subnet 10.1.1.0/24]
        APP[App subnet 10.1.2.0/24]
        DATA[Data subnet 10.1.3.0/24]
    end
    ENTRA[Entra ID<br/>MFA + Conditional Access + PIM] --> FW
    SPOKE --> FW
    FW --> LAW[Log Analytics Workspace<br/>Single workspace for the lab]
    SPOKE --> LAW
    DFC[Defender for Cloud<br/>Foundational CSPM] --> LAW
```

The full design, decisions, and control mappings are in
`architecture/landing-zone.md`; identity, network, logging, monitoring,
and incident-response diagrams live in the other `architecture/` docs
(see `diagrams/README.md`).

## 12. Testing Instructions

See [TESTING.md](TESTING.md). Summary: all 3 policy JSON files parse and are audit-only; the Terraform example was validated 2026-12-01 with Terraform 1.9.8 (`terraform fmt -check` clean, `terraform init -backend=false` + `terraform validate` passed) and with Checkov 3.4.14 (38 passed, 3 remaining findings documented as accepted — see below); the Bicep example was validated 2026-12-01 with the standalone Bicep CLI 0.49.2 (`bicep build` + `bicep lint` pass) — validated, not deployed, and no `terraform apply` was run. The PowerShell script was read through for syntax and cmdlet names, not executed (no Azure subscription in this environment). Full commands, versions, and outputs: [docs/demonstrations/azure-validation.md](docs/demonstrations/azure-validation.md).

**Continuous Integration.** Every push and pull request runs
`.github/workflows/ci.yml`: `tools/validate.py` parses the 3 policy
definitions and confirms each uses an audit-only effect, the validator's
pytest suite (`tests/test_policy_validate.py`) runs, then Terraform
is installed on the runner and `terraform fmt -check` and
`terraform validate` run against `terraform/` (init with `-backend=false`,
so no state or cloud access is involved). Run the policy check locally
with:

```bash
python tools/validate.py
```

**Policy validator.** `tools/policy_validate.py` goes further than the CI
parse check: it verifies the `$schema`, mode, `policyRule` if/then, that
the effect is a real Azure Policy effect, that `auditIfNotExists` carries
its `details`, that the `name` matches the filename, and that every
`parameters('...')` reference in the rule is defined. Its pytest suite
is `tests/test_policy_validate.py`.

```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements-dev.txt
.venv/bin/python tools/policy_validate.py
.venv/bin/python -m pytest tests/ -q
# 3/3 policies passed, 8 passed
```

![Policy validator and pytest output](docs/images/tests.png)

*Actual output of `tools/policy_validate.py` and `pytest tests/` — 3/3 policies passed, 8 tests passed.*

## 13. Security Considerations

- No real tenant, subscription, or credential data anywhere in the repository.
- Policies are audit-only — they cannot block or change resources.
- IaC defaults are secure: TLS 1.2 minimum, HTTPS-only storage, public network access disabled, blob public access disabled, shared-key auth disabled, SAS tokens expire after 90 days, queue logging on, storage reachable only via private endpoint, default network action Deny.
- Checkov 3.4.14 on the Terraform example: 38 passed. The 3 remaining findings are accepted and documented, not silenced: LRS replication (lab cost choice — geo-redundancy is not needed for synthetic lab data), customer-managed-key encryption (needs a Key Vault; Microsoft-managed keys are acceptable for synthetic lab data), and queue logging, which is implemented via the standalone `azurerm_storage_account_queue_properties` resource that Checkov 3.4.14 does not evaluate (its check only reads the deprecated inline block). See [docs/demonstrations/azure-validation.md](docs/demonstrations/azure-validation.md).
- Break-glass accounts are excluded from Conditional Access by design and must be monitored, not forgotten.
- See [SECURITY.md](SECURITY.md).

## 14. Known Limitations

- **Nothing was deployed.** The designs are unproven against a live tenant; deployment may surface issues (e.g. storage account name uniqueness, policy evaluation delays).
- Terraform/Bicep examples were not deployed — the Terraform example was
  validated with `terraform validate` (2026-12-01, Terraform 1.9.8) and
  Checkov 3.4.14 but never applied; the Bicep example was validated with
  the standalone Bicep CLI 0.49.2 (`bicep build` + `bicep lint` pass,
  2026-12-01) but never deployed.
- Storage uses LRS replication and Microsoft-managed-key encryption by
  design (lab cost/simplicity choice for synthetic data); geo-redundancy
  and customer-managed keys are documented future improvements, not
  implemented.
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
| Policy validation tool | Implemented and tested — `tools/policy_validate.py`, pytest 8 passed 2026-12-01 |
| Terraform example | Implemented — validated 2026-12-01 (`terraform fmt -check` clean, `terraform validate` passed, Terraform 1.9.8; Checkov 3.4.14: 38 passed, 3 accepted findings documented); never applied, no resources created |
| Bicep example | Implemented — validated 2026-12-01 with standalone Bicep CLI 0.49.2 (`bicep build` + `bicep lint` pass); never deployed |
| PowerShell checklist | Implemented — not executed; needs Az module + subscription |
| Deployment | Planned — requires explicit approval and cost estimate |

## Run it — policy validator

`tools/policy_validate.py` validates the definitions in `policies/` —
schema, mode, `policyRule` if/then, effect, `details` where the effect
needs them, `displayName`, `name` matching the filename, and parameter
references. Standard library only.

```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements-dev.txt
.venv/bin/python tools/policy_validate.py
```

Real output from this lab (2026-12-01):

```text
OK   audit-diagnostic-settings.json
OK   audit-public-network-access.json
OK   audit-storage-secure-transfer.json
3/3 policies passed
```

Exit code 0 when all pass, 1 when any file fails. Check a single file:

```bash
.venv/bin/python tools/policy_validate.py policies/audit-diagnostic-settings.json
```

To run the validator's own tests:

```bash
.venv/bin/python -m pytest tests/ -q
# 8 passed
```
