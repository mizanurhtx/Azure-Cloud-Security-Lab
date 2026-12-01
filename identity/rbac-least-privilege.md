# Least-Privilege RBAC

> Design document. Role names are Microsoft built-in roles as documented in Microsoft Learn (verified 2026-12-01). No assignments were made in any tenant.

## Principle

Every identity gets the smallest built-in role that lets it do its job, at the narrowest scope (resource group, not subscription), for the shortest time (PIM eligible, not permanent).

## Built-in roles used in the lab

| Role | What it allows | Who gets it | Scope |
|---|---|---|---|
| Reader | Read resources, no changes | Lab user, auditors | Workload resource group |
| Contributor | Create/manage resources, cannot grant access | Lab engineer (via PIM) | Workload resource group |
| Security Admin | Manage security policies, Defender for Cloud, view recommendations | Security lead | Subscription |
| Key Vault Secrets Officer | Manage secrets in Key Vault | Lab engineer (via PIM) | Key Vault resource |
| Storage Blob Data Reader | Read blob data (data plane) | Monitoring service principal | Storage account |
| Log Analytics Reader | Read logs, run KQL | SOC analyst | Log Analytics workspace |
| Network Contributor | Manage VNets, NSGs, firewall | Network engineer (via PIM) | Hub resource group |
| User Access Administrator | Manage RBAC assignments | Break-glass / tenant owner only | Management group |

## Roles deliberately NOT used

| Role | Why not |
|---|---|
| Owner | Grants RBAC management; only the tenant owner holds it, and only via PIM |
| Global Administrator | Entra directory role, not an Azure RBAC role; assigned only as PIM-eligible, never standing |
| Contributor at subscription scope | Too broad; a compromised contributor could create resources anywhere in the subscription |

## Rules

1. No standing Owner or Global Administrator.
2. No role assignment at management-group scope in the lab.
3. Service principals get data-plane roles (e.g. Storage Blob Data Reader), not Contributor, unless they genuinely deploy resources.
4. Every assignment is reviewed monthly; unused assignments are removed.
5. Custom roles are not created in this lab — built-in roles cover the lab's needs, and custom roles add review burden.

## Control mapping

- MCSB IM-1 (identity and access management), IM-7 (privileged access)
- CIS Benchmark v2.0: 1.x (identity), 6.x (access control)
- NIST SP 800-53 Rev. 5: AC-2, AC-6 (least privilege)
