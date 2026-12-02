# Testing Report — Azure Cloud Security Lab

Verification date: **2026-12-01**. Environment: Linux. Terraform was installed temporarily for validation (1.9.8, removed afterwards); the Azure CLI is **not installed** in this environment, and no Azure subscription or tenant is available. All results below are honest about what was and was not validated.

## Test classification

| Item | Status |
|---|---|
| Azure Policy definitions (3 JSON files) | Implemented and tested — all parse as valid JSON; structural validation via `tools/policy_validate.py` (see below) |
| Architecture documentation (6 docs) | Documentation only |
| Identity design documents (4 docs) | Documentation only |
| Network segmentation design | Documentation only |
| Monitoring documents | Documentation only |
| Terraform example (`main.tf`) | Implemented and tested (static validation only) — `terraform fmt -check` clean, `terraform init -backend=false` + `terraform validate` passed with Terraform 1.9.8 on 2026-12-01; never applied, no resources created |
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

### Policy validator — `tools/policy_validate.py` (2026-12-01)

The hand checks above are now automated and stricter. The validator
checks each definition for: the policyDefinition `$schema`, a mode of
`All` or `Indexed`, a `policyRule` with `if`/`then`, an effect from the
documented Azure Policy effect list, `details` (with `type` and
`existenceCondition`) when the effect is `auditIfNotExists` /
`deployIfNotExists`, a `displayName`, a `name` matching the filename,
and every `parameters('...')` reference defined in `parameters`. Covered
by `tests/test_policy_validate.py`.

```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements-dev.txt
.venv/bin/python tools/policy_validate.py
.venv/bin/python -m pytest tests/ -q
```

Result (2026-12-01, exit code 0): `3/3 policies passed`, pytest
`8 passed`. A deliberately broken definition (unknown effect, missing
schema and displayName) exits 1 and names each problem.

### Terraform — validated (static only, never applied)

Validated 2026-12-01 with Terraform 1.9.8 (installed temporarily for this check):

```bash
terraform fmt -check -diff terraform/   # clean after a formatting fix (alignment, lines 70-73)
terraform init -backend=false          # provider downloaded, no state, no cloud access
terraform validate                     # Success! The configuration is valid.
```

The file was also written against the AzureRM provider documentation (verified 2026-12-01) and reviewed for: version constraints (`required_version` range and provider `~> 4.0` constraint), secure defaults (TLS 1.2, HTTPS-only, public network access disabled), variables with validation, and cleanup instructions. **Validation is not deployment**: nothing was applied and no Azure resources were created. Run `terraform plan` (plan only — no apply without approval) before any use. The same checks run in CI on every push (`.github/workflows/ci.yml`).

### Bicep — not executed

`az` is not installed in this environment. The file was reviewed against Microsoft Learn Bicep documentation (verified 2026-12-01). Run `az bicep build --file bicep/main.bicep` before any use.

### PowerShell script — not executed

The script was reviewed by hand for read-only behaviour (only `Get-*` cmdlets; no `Set-`, `New-`, or `Remove-` calls except object construction). It was not run because there is no Azure subscription in this environment. Run it only against a subscription you own, with Reader access.

### Mermaid diagrams

Diagrams were checked by eye for matching syntax (balanced brackets, valid flowchart keywords). They were not rendered in this environment; they render natively on GitHub.

## What would complete validation

1. On Windows with Terraform installed: `terraform fmt -check`, `terraform init -backend=false`, `terraform validate`, `terraform plan` (plan only — no apply without approval; plan needs `az login` and a subscription).
2. With the Azure CLI: `az bicep build --file bicep/main.bicep`.
3. Against a personal subscription: run the PowerShell checklist script and record the output.
4. If the Terraform example is ever applied (approval required): record the real `terraform plan` output and the resulting secure-score change in Defender for Cloud.
