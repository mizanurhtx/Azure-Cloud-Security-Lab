# Azure Policy — Design

> All policy definitions in this folder use **audit** (or `auditIfNotExists`) effect only. They report non-compliance; they never block, deny, or modify resources. Do not change the effect to `deny` without approval and testing.

## Definitions

| File | What it audits | Effect |
|---|---|---|
| `audit-storage-secure-transfer.json` | Storage accounts without HTTPS-only (`supportsHttpsTrafficOnly = false`) | audit |
| `audit-diagnostic-settings.json` | Storage accounts and Key Vaults without a diagnostic setting to the Log Analytics workspace | auditIfNotExists |
| `audit-public-network-access.json` | Key Vaults and Storage accounts with public network access not disabled | audit |

## Structure of a policy definition

- **`$schema`** — the policy definition schema (`2019-04-01/policyDefinition.json`).
- **`mode`** — `Indexed` means the policy evaluates resource types that support tags and location (the standard choice for resource policies; `All` is for subscription-level resources).
- **`policyRule.if`** — the condition that selects resources.
- **`policyRule.then.effect`** — `audit` records non-compliance; `auditIfNotExists` checks for the existence of a related resource (here, a diagnostic setting).
- **`parameters`** — values supplied at assignment time, e.g. the Log Analytics workspace resource ID. Never hardcode a real workspace ID in the definition.

## Assignment (not performed in this lab)

To use these in a real tenant, assign them at the management-group or subscription scope with the Azure CLI (example only — do not run without approval):

```powershell
az policy definition create --name audit-storage-secure-transfer `
  --rules policies/audit-storage-secure-transfer.json --mode Indexed
az policy assignment create --name audit-storage-https `
  --policy audit-storage-secure-transfer --scope /subscriptions/<subscription-id>
```

## Why audit-only

- A `deny` effect can block legitimate deployments and break automation; in a lab it teaches the wrong lesson.
- Audit findings feed the assessment checklist and the secure-score review, which is the lab's learning objective.
- Moving to `deny` is a production change requiring a change request, report-only evaluation, and an exemption process.

## Control mapping

- MCSB: LT-1 (logging), NS-4 (network isolation), DP-3 (data protection)
- CIS Benchmark v2.0: 3.x (storage), 5.x (logging and monitoring)
- NIST SP 800-53 Rev. 5: AU-2, SC-8, CM-2
