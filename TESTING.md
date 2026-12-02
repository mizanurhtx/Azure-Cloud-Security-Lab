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
| Terraform example (`main.tf`) | Implemented and tested (static validation only) — `terraform fmt -check` clean, `terraform init -backend=false` + `terraform validate` passed with Terraform 1.9.8 on 2026-12-01; Checkov 3.4.14 run 2026-12-01 (38 passed, 3 accepted findings documented below); never applied, no resources created |
| Bicep example (`main.bicep` + `storage.bicep`) | Implemented and tested (static validation only) — `bicep build` + `bicep lint` pass with standalone Bicep CLI 0.49.2 on 2026-12-01; never deployed |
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

### Bicep — validated with the standalone Bicep CLI (2026-12-01)

No Azure CLI is installed in this environment, so the standalone Bicep CLI
binary was downloaded from the official Azure/bicep GitHub releases
(`bicep-linux-x64`, version 0.49.2) into a scratch directory outside the
repository. No Azure CLI, subscription, or tenant was involved.

```bash
bicep build bicep/main.bicep --outdir /tmp/bicep-out   # exit 0, main.json emitted
bicep lint bicep/main.bicep                            # exit 0, no diagnostics
bicep build bicep/storage.bicep --outdir /tmp/bicep-out2  # exit 0
```

Result: build and lint pass for both files. This run caught and fixed a real
defect: the original single-file version set `scope: labRg` on the storage
account resource, which Bicep rejects (BCP037/BCP139 — a subscription-scoped
file cannot scope a storage account directly). The fix splits the storage
account into `bicep/storage.bicep` (resource-group scope) and deploys it
from `main.bicep` as a module. The module also adds the secure defaults the
Terraform example already had: `networkAcls.defaultAction: 'Deny'`,
blob versioning, and 7-day soft delete.

### Checkov — IaC security scan (2026-12-01)

Checkov 3.4.14, installed in a scratch venv (`pip install checkov`).
Static scan only — no Azure access.

```bash
checkov -d terraform --framework terraform   # 38 passed, 3 failed
checkov -d bicep --framework bicep           # 5 passed, 2 failed
```

Terraform findings fixed by this round: blob public access
(`allow_nested_items_to_be_public = false`, CKV_AZURE_190 /
CKV2_AZURE_47), shared-key auth disabled (CKV2_AZURE_40), 90-day SAS
expiry (CKV2_AZURE_41), queue logging (CKV_AZURE_33 — implemented via
the standalone `azurerm_storage_account_queue_properties` resource, since
the inline block is deprecated in azurerm 4.x), missing private endpoint
(CKV2_AZURE_33 — VNet, subnet, private DNS zone, and private endpoint
added), and missing NSG on the new subnet (CKV2_AZURE_31).

Remaining Terraform findings — accepted, documented, not silenced:

| Check | Why accepted |
|---|---|
| CKV_AZURE_33 (queue logging) | The control **is implemented** via the standalone queue-properties resource. Checkov 3.4.14's check only reads the deprecated inline `queue_properties` block on `azurerm_storage_account` (verified in the check's source: `StorageAccountLoggingQueueServiceEnabled.py`, `supported_resources = ['azurerm_storage_account']`), so it cannot see the standalone resource. Scanner limitation, not a missing control. |
| CKV_AZURE_206 (replication) | LRS is a deliberate lab cost choice. Geo-redundancy is not needed for synthetic lab data; changing it to GRS would raise cost for no lab benefit. |
| CKV2_AZURE_1 (customer-managed key) | CMK encryption needs a Key Vault and key-rotation design. Microsoft-managed keys are acceptable for synthetic lab data; CMK is a documented future improvement. |

Remaining Bicep findings — accepted, documented:

| Check | Why accepted |
|---|---|
| CKV_AZURE_43 (naming rules) | False positive. The storage name `stseclabexample01` is 17 lowercase alphanumeric characters — it complies with Azure's 3–24 character rule. Checkov flags it because the name is supplied through a parameter rather than a literal. |
| CKV_AZURE_206 (replication) | Same LRS lab-cost choice as Terraform. |

Full commands, versions, and outputs are recorded in
`docs/demonstrations/azure-validation.md`.

### PowerShell script — not executed

The script was reviewed by hand for read-only behaviour (only `Get-*` cmdlets; no `Set-`, `New-`, or `Remove-` calls except object construction). It was not run because there is no Azure subscription in this environment. Run it only against a subscription you own, with Reader access.

### Mermaid diagrams

Diagrams were checked by eye for matching syntax (balanced brackets, valid flowchart keywords). They were not rendered in this environment; they render natively on GitHub.

## What would complete validation

1. On Windows with Terraform installed: `terraform fmt -check`, `terraform init -backend=false`, `terraform validate`, `terraform plan` (plan only — no apply without approval; plan needs `az login` and a subscription).
2. Bicep is now validated with the standalone Bicep CLI 0.49.2 (see above); re-run `bicep build` + `bicep lint` after any Bicep change.
3. Against a personal subscription: run the PowerShell checklist script and record the output.
4. If the Terraform example is ever applied (approval required): record the real `terraform plan` output and the resulting secure-score change in Defender for Cloud.
