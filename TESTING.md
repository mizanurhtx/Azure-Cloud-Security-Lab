# Testing Report — Azure Cloud Security Lab

Verification date: **2026-12-01**. Environment: Linux. Terraform and the Azure CLI are **not installed** in this environment, and no Azure subscription or tenant is available. All results below are honest about what was and was not validated.

## Test classification

| Item | Status |
|---|---|
| Azure Policy definitions (3 JSON files) | Implemented and tested — all parse as valid JSON |
| Architecture documentation (6 docs) | Documentation only |
| Identity design documents (4 docs) | Documentation only |
| Network segmentation design | Documentation only |
| Monitoring documents | Documentation only |
| Terraform example (`main.tf`) | Implemented but not fully tested — syntax reviewed by hand against the AzureRM provider docs; `terraform fmt` / `terraform validate` not run (Terraform not installed) |
| Bicep example (`main.bicep`) | Implemented but not fully tested — `az bicep build` not run (Azure CLI not installed) |
| PowerShell checklist script | Implemented but not fully tested — not executed (no Azure subscription in this environment) |
| Deployment of any Azure resource | Planned — requires explicit approval and a cost estimate |

## Validation actually performed

### JSON validation — passed

Command:

```bash
python3 -c "import json, glob; [json.load(open(f)) for f in glob.glob('policies/*.json')]"
```

Result: all 3 policy files parse as valid JSON:

- `policies/audit-storage-secure-transfer.json` — valid
- `policies/audit-diagnostic-settings.json` — valid
- `policies/audit-public-network-access.json` — valid

Each definition was also checked by hand for: correct `$schema` (`2019-04-01/policyDefinition.json`), `audit` / `auditIfNotExists` effect only, no `deny` effect, no hardcoded subscription or workspace IDs (the workspace ID is a parameter).

### Terraform — not executed

`terraform` is not installed in this environment (`which terraform` returns nothing). The file was written against the AzureRM provider documentation (verified 2026-12-01) and reviewed for: pinned `required_version` and provider version, secure defaults (TLS 1.2, HTTPS-only, public network access disabled), variables with validation, and cleanup instructions. **This is not a substitute for `terraform validate`.** Run the commands in `terraform/README.md` on a Windows machine with Terraform installed before any use.

### Bicep — not executed

`az` is not installed in this environment. The file was reviewed against Microsoft Learn Bicep documentation (verified 2026-12-01). Run `az bicep build --file bicep/main.bicep` before any use.

### PowerShell script — not executed

The script was reviewed by hand for read-only behaviour (only `Get-*` cmdlets; no `Set-`, `New-`, or `Remove-` calls except object construction). It was not run because there is no Azure subscription in this environment. Run it only against a subscription you own, with Reader access.

### Mermaid diagrams

Diagrams were checked by eye for matching syntax (balanced brackets, valid flowchart keywords). They were not rendered in this environment; they render natively on GitHub.

## What would complete validation

1. On Windows with Terraform installed: `terraform fmt -check`, `terraform init`, `terraform validate`, `terraform plan` (plan only — no apply without approval).
2. With the Azure CLI: `az bicep build --file bicep/main.bicep`.
3. Against a personal subscription: run the PowerShell checklist script and record the output.
4. If the Terraform example is ever applied (approval required): record the real `terraform plan` output and the resulting secure-score change in Defender for Cloud.
