# Identity Architecture — Microsoft Entra ID

> **Lab status: design only.** No tenant was accessed. Policy names below are design specifications, not exports from a tenant. Verified against Microsoft Learn on 2026-12-01.

## Objective

Define how identities are organised, authenticated, and governed in the lab tenant, using Microsoft Entra ID as the single identity control plane.

## Architecture

```mermaid
flowchart LR
    U[Users] --> ENTRA[Microsoft Entra ID]
    ENTRA --> MFA[MFA: Authenticator push / FIDO2]
    ENTRA --> CA[Conditional Access policies]
    CA --> PIM[Privileged Identity Management]
    PIM --> ROLES[Eligible RBAC assignments]
    ENTRA --> APPS[Enterprise apps / service principals]
    ENTRA --> LOGS[Sign-in & audit logs → Log Analytics]
```

## Design decisions

| Decision | Rationale | Control mapping |
|---|---|---|
| Cloud-only lab accounts in a dedicated tenant; no hybrid sync | No on-premises AD exists in the lab; sync would add attack surface | MCSB IM-1 |
| MFA required for all users (see `identity/mfa-enforcement.md`) | Password-only sign-in is the most common initial-access vector | MCSB IM-6, CIS 6.1 |
| Break-glass accounts: two, excluded from CA, monitored | Recovery path if CA misconfiguration locks everyone out; each use raises an alert | MCSB IM-2, CIS 6.2 |
| No standing privileged access — PIM eligible assignments only | Standing admin is standing risk | MCSB IM-7, CIS 6.8 |
| Service principals with certificates, never client secrets in code | Secrets in code leak; certificates rotate and are stored in Key Vault | MCSB IM-3 |
| Guest access disabled by default in the lab | External collaboration is out of scope; B2B would need its own review | MCSB IM-5 |
| Passwordless where practical (FIDO2 / Windows Hello for Business) | Phishing-resistant authentication for admin accounts | MCSB IM-6 |

## Identity types in the lab

| Type | Examples | Notes |
|---|---|---|
| Human admin | lab-admin (eligible Global Administrator via PIM) | MFA + FIDO2, no standing rights |
| Human user | lab-user | Reader on the workload resource group |
| Service principal | terraform-sp, monitoring-sp | Least-privilege RBAC, certificate auth, expiry tracked |
| Managed identity | System-assigned on the lab VM / Function | No credentials to manage; preferred over service principals where supported |
| Break-glass | bg-admin-01, bg-admin-02 | Excluded from Conditional Access, alert on any sign-in |

## Sign-in logging

All sign-in and audit logs flow to the Log Analytics workspace (see `architecture/logging-architecture.md`). Review the sign-in log weekly in the lab; in production this would be a Defender for Cloud / Sentinel alert.
