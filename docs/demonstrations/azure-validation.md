# Azure Validation Evidence — Static Validation Only

**Validation date:** 2026-12-01
**Environment:** Linux, Python 3.12.3, Terraform 1.9.8, standalone Bicep CLI 0.49.2, Checkov 3.4.14, pytest 9.2.0

> **No Azure deployment was performed. No Azure subscription or tenant was
> touched, no credentials were used, and no billable resources were created.**
> Everything below is static validation: syntax, schema, formatting, and
> security scanning of the files in this repository. `terraform plan` and
> `terraform apply` were never run (plan requires `az login` and a
> subscription). Nothing in this document claims a live Azure deployment.

## How to reproduce

Terraform was not installed on this machine, so the exact Terraform 1.9.8
binary was downloaded from HashiCorp releases and checksum-verified
(`sha256sum` matched the published `SHA256SUMS` entry) into a scratch
directory outside the repository. The Bicep CLI was downloaded the same way
from the official Azure/bicep GitHub releases (`bicep-linux-x64`,
v0.49.2). Checkov was installed with `pip install checkov` into a scratch
venv. None of these tools were committed to the repository.

```bash
# Terraform (binary: ~/workspace/.audit/terraform/terraform)
terraform fmt -check -diff terraform/
terraform init -backend=false -input=false   # downloads the azurerm provider; no state, no cloud access
terraform validate

# Bicep (binary: ~/workspace/.audit/bicep/bicep)
bicep build bicep/main.bicep --outdir /tmp/bicep-out
bicep lint bicep/main.bicep
bicep build bicep/storage.bicep --outdir /tmp/bicep-out2

# Policy validator + tests (repo venv)
.venv/bin/python tools/policy_validate.py
.venv/bin/python -m pytest tests/ -q

# Checkov (scratch venv: ~/workspace/.audit/checkov-venv)
checkov -d terraform --framework terraform
checkov -d bicep --framework bicep
```

## 1. Policy validator + pytest — 8 passed

```text
$ .venv/bin/python tools/policy_validate.py
OK   audit-diagnostic-settings.json
OK   audit-public-network-access.json
OK   audit-storage-secure-transfer.json
3/3 policies passed

$ .venv/bin/python -m pytest -v
platform linux -- Python 3.12.3, pytest-9.2.0
collected 8 items
tests/test_policy_validate.py::test_real_policies_pass PASSED
tests/test_policy_validate.py::test_audit_policy_passes PASSED
tests/test_policy_validate.py::test_bad_effect_reported PASSED
tests/test_policy_validate.py::test_missing_policy_rule_reported PASSED
tests/test_policy_validate.py::test_undefined_parameter_reported PASSED
tests/test_policy_validate.py::test_audit_if_not_exists_without_details_reported PASSED
tests/test_policy_validate.py::test_name_filename_mismatch_reported PASSED
tests/test_policy_validate.py::test_invalid_json_reported PASSED
8 passed in 0.06s
```

All 3 policy definitions are audit-only (`audit`, `auditIfNotExists`); no
`deny` effect, no hardcoded subscription or workspace IDs.

## 2. Terraform — fmt clean, validate passed

```text
$ terraform fmt -check -diff
(exit 0 — no diff)

$ terraform init -backend=false -input=false
(exit 0 — provider azurerm ~> 4.0 downloaded; no state file, no cloud access)

$ terraform validate
Success! The configuration is valid.
```

Resources validated: resource group, storage account, Log Analytics
workspace (90-day retention), VNet (10.1.0.0/16), private-endpoint subnet
(10.1.4.0/24), NSG, private DNS zone, and private endpoint for blob
storage.

## 3. Bicep — build + lint pass (after fixing a real defect)

```text
$ bicep --version
Bicep CLI version 0.49.2 (b34271ac51)

$ bicep build bicep/main.bicep --outdir /tmp/bicep-out
(exit 0 — main.json emitted)

$ bicep lint bicep/main.bicep
(exit 0 — no diagnostics)

$ bicep build bicep/storage.bicep --outdir /tmp/bicep-out2
(exit 0 — storage.json emitted)
```

**Defect found and fixed by this run.** The original single-file
`bicep/main.bicep` failed to build:

```text
bicep/main.bicep(34,3) : Error BCP037: The property "scope" is not allowed
on objects of type "Microsoft.Storage/storageAccounts".
bicep/main.bicep(34,10) : Error BCP139: A resource's scope must match the
scope of the Bicep file for it to be deployable. You must use modules to
deploy resources to a different scope.
```

A subscription-scoped file cannot set `scope` on a storage account
directly. The fix splits the storage account into `bicep/storage.bicep`
(resource-group scope), deployed from `main.bicep` as a module. The
module also adds the secure defaults the Terraform example already had:
`networkAcls.defaultAction: 'Deny'`, blob versioning, and 7-day soft
delete. The compiled ARM template was inspected to confirm the settings
are actually emitted:

```text
Microsoft.Storage/storageAccounts
  networkAcls: {'defaultAction': 'Deny', 'bypass': 'AzureServices'}
  publicNetworkAccess: Disabled
  allowBlobPublicAccess: False
Microsoft.Storage/storageAccounts/blobServices
  versioning: True  deleteRetention: {'enabled': True, 'days': 7}
```

## 4. Checkov — IaC security scan

Checkov 3.4.14, static scan only, no Azure access.

### Terraform — before fixes: 7 passed / 8 failed; after fixes: 38 passed / 3 failed

Findings fixed in this round:

| Check | Finding | Fix |
|---|---|---|
| CKV_AZURE_190, CKV2_AZURE_47 | Blob public access not explicitly disabled | `allow_nested_items_to_be_public = false` |
| CKV2_AZURE_40 | Shared-key (account-key) auth enabled | `shared_access_key_enabled = false` — Entra ID auth only |
| CKV2_AZURE_41 | No SAS expiry policy | `sas_policy { expiration_period = "90.00:00:00" }` |
| CKV_AZURE_33 | Queue-service logging off | Logging enabled (read/write/delete, 7-day retention) via the standalone `azurerm_storage_account_queue_properties` resource |
| CKV2_AZURE_33 | No private endpoint, yet public network access is disabled — the account would be unreachable | VNet, dedicated subnet, private DNS zone, and private endpoint added |
| CKV2_AZURE_31 | New subnet had no NSG | Deny-by-default NSG added and associated |

Remaining Terraform findings — accepted and documented, not silenced:

| Check | Disposition |
|---|---|
| CKV_AZURE_33 (queue logging) | **Implemented; scanner limitation.** The logging control exists via the standalone queue-properties resource. Checkov 3.4.14's check only reads the deprecated inline `queue_properties` block on `azurerm_storage_account` — verified in the check's source (`StorageAccountLoggingQueueServiceEnabled.py`, `supported_resources = ['azurerm_storage_account']`) — so it cannot see the standalone resource. The inline block is deprecated in azurerm 4.x and removed in v5, so reverting to it would trade a scanner pass for a deprecation warning. |
| CKV_AZURE_206 (replication) | **Accepted trade-off.** LRS is a deliberate lab cost choice; geo-redundancy is not needed for synthetic lab data. |
| CKV2_AZURE_1 (customer-managed key) | **Accepted; future improvement.** CMK encryption needs a Key Vault and key-rotation design. Microsoft-managed keys are acceptable for synthetic lab data. |

### Bicep — before fixes: 4 passed / 3 failed; after fixes: 5 passed / 2 failed

| Check | Disposition |
|---|---|
| CKV_AZURE_35 (default network action) | **Fixed** — `networkAcls.defaultAction: 'Deny'` added to the storage module. |
| CKV_AZURE_43 (naming rules) | **False positive.** The storage name `stseclabexample01` is 17 lowercase alphanumeric characters, which complies with Azure's 3–24 character naming rule. Checkov flags it because the name is supplied through a parameter rather than a literal. |
| CKV_AZURE_206 (replication) | **Accepted** — same LRS lab-cost choice as Terraform. |

## 5. Design review — Entra ID, RBAC, network, storage, logging, policies

The architecture and identity documents were re-read against the IaC in
this round. No genuine defects were found in the designs themselves:

- **Entra ID / RBAC** (`identity/`): only real built-in role names, scoped
  to resource groups (not subscription), PIM-eligible rather than standing
  for privileged roles, Owner/Global Administrator excluded from standing
  access. Consistent with the least-privilege rules stated in the docs.
- **Network segmentation** (`architecture/network-segmentation.md`):
  deny-by-default NSGs per subnet, no public IPs on workload resources,
  Azure Firewall as the single egress point, Bastion instead of public
  RDP/SSH. The Terraform example now implements the design's private
  endpoint requirement; the documented web/app/data subnets (10.1.1–3.0/24)
  remain design-only — the IaC subnet (10.1.4.0/24) was chosen outside
  that range to avoid implying those subnets exist.
- **Storage / Key Vault**: storage secure defaults are implemented in
  both IaC examples (see §2–§4). Key Vault appears in the design docs
  only — there is no Key Vault resource in the IaC, which is why
  customer-managed-key encryption is an accepted gap (CKV2_AZURE_1 above),
  not an oversight.
- **Diagnostics / logging** (`architecture/logging-architecture.md`):
  diagnostic settings are documented per resource with 90-day retention
  to a single Log Analytics workspace; the audit-diagnostic-settings
  policy enforces them at audit effect. No diagnostic settings exist in
  the IaC examples because the example resources are not deployed —
  `terraform plan` output would be the next evidence step, and it requires
  a subscription.
- **Policies** (`policies/`): all 3 definitions are audit-only and pass
  the strict validator (§1). No policy claims enforcement.
- **PowerShell checklist** (`powershell/`): read-only confirmed — no
  `Set-`/`New-`/`Remove-` cmdlets; only `Get-*` reads plus
  `Connect-AzAccount` for sign-in. Not executed (no subscription).

## 6. What was NOT validated

- No `terraform plan` or `terraform apply` — requires `az login` and a
  subscription. The configuration may surface issues at plan time (e.g.
  storage account name uniqueness).
- No deployment of any resource, no Defender for Cloud enablement, no
  Sentinel, no Conditional Access policy creation in a tenant.
- The PowerShell checklist was not executed against a real subscription.
- Mermaid diagrams were checked by eye for syntax; they render natively
  on GitHub and were not rendered locally in this round.

## 7. Change summary (this round)

| File | Change |
|---|---|
| `terraform/main.tf` | Storage hardening (blob public access off, shared-key auth off, 90-day SAS expiry, queue logging via standalone resource); VNet + subnet + NSG + private DNS zone + private endpoint added; header comment updated |
| `bicep/main.bicep` | Rewritten: storage moved to a module; header comment updated (validated with Bicep CLI 0.49.2) |
| `bicep/storage.bicep` | New: storage account module with Deny default network action, versioning, 7-day soft delete |
| `.github/workflows/ci.yml` | Bicep build + lint step added (pinned standalone Bicep CLI v0.49.2) so the BCP037/BCP139 defect cannot regress |
| `README.md` | Testing, security, limitations, and status sections updated to the validated state; link to this document |
| `TESTING.md` | Bicep section rewritten (validated, not "not executed"); Checkov section added with findings and dispositions |
| `terraform/README.md` | Secure-defaults table and cost note updated for the new resources |
| `CHANGELOG.md` | `[1.1.0] - 2026-12-01` entry |
| `docs/demonstrations/azure-validation.md` | This file (new) |
