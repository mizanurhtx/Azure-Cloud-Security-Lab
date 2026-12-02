# Terraform — Validation, Deployment, and Cleanup

## Status

**Not deployed. Validated 2026-12-01 with Terraform 1.9.8** (`terraform fmt -check` clean, `terraform init -backend=false` + `terraform validate` passed; see `TESTING.md`). Validation is not deployment: nothing was applied and no resources were created. The file was written against the AzureRM provider documentation (verified 2026-12-01). Re-run the commands below before relying on this file in a new environment.

## Validate (Windows PowerShell)

```powershell
cd terraform
terraform fmt -check -diff
terraform init -backend=false
terraform validate
terraform plan
```

`terraform fmt -check` confirms formatting; `terraform validate` checks syntax and provider schema. `terraform init -backend=false` validates offline, with no state and no cloud access. `terraform plan` needs Azure credentials and a subscription (`az login` first) — it shows exactly what would be created. Review the plan output before any apply.

## Deploy (only with explicit approval)

```powershell
terraform apply
```

Before applying:

1. Authenticate: `az login` and `az account set --subscription <subscription-id>`.
2. Estimate cost with the [Azure Pricing Calculator](https://azure.microsoft.com/pricing/calculator/) — the example creates a resource group, one Standard LRS storage account, one PerGB2018 Log Analytics workspace (90-day retention), one VNet with a subnet and NSG, one private endpoint, and one private DNS zone. At lab scale this is a few dollars per month (the private endpoint adds a small hourly charge), but **verify the estimate yourself**; prices change.
3. Confirm the storage account name `stseclabexample01` is globally unique — storage account names must be unique across all of Azure. If it is taken, change the name.

## Cleanup

```powershell
terraform destroy
```

This deletes every resource the configuration created. Verify in the Azure portal afterwards that the resource group is gone — `terraform destroy` is the only supported cleanup path for resources it created.

## Secure defaults in main.tf

| Setting | Value | Why |
|---|---|---|
| `min_tls_version` | TLS1_2 | Blocks TLS 1.0/1.1 |
| `https_traffic_only_enabled` | true | No plaintext HTTP to storage |
| `public_network_access_enabled` | false | Private endpoint only |
| `allow_nested_items_to_be_public` | false | Blob public access disabled |
| `shared_access_key_enabled` | false | Account-key auth off — Entra ID auth only |
| `sas_policy.expiration_period` | 90 days | SAS tokens cannot be long-lived |
| `blob_properties.versioning_enabled` | true | Recovery from accidental overwrite |
| `queue_properties` logging (standalone resource) | read/write/delete, 7-day retention | Queue-service audit trail |
| Private endpoint (`pe-storage-blob`) | blob subresource, private DNS zone | Blob traffic never traverses the public internet |
| NSG on private-endpoint subnet | deny Internet inbound | Deny-by-default on every subnet |
| `retention_in_days` | 90 | Matches the logging architecture |
| Provider version | `~> 4.0` (4.x constraint, not an exact pin) | Reproducible builds |
| Terraform version | `>= 1.5.0, < 2.0.0` | Avoids untested major upgrades |

## Cost note

**$0 while not deployed.** The estimate for a deployed lab is a few dollars per month (storage + Log Analytics ingestion), but that is an estimate, not a quote — use the Pricing Calculator before applying.
