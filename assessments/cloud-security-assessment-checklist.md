# Cloud Security Assessment Checklist

> Use this checklist to assess the lab design (or a real tenant, with the same items). Mark each item Pass / Fail / Not applicable, with evidence. Mapped to the Microsoft Cloud Security Benchmark (MCSB) and CIS Azure Foundations Benchmark v2.0. Verified 2026-12-01.

## 1. Identity and access (MCSB IM, CIS 1.x)

| # | Check | Control | Result | Evidence |
|---|---|---|---|---|
| 1.1 | MFA required for all users via Conditional Access | MCSB IM-6, CIS 1.x | | CA-01 policy |
| 1.2 | MFA required for administrative roles | MCSB IM-6, CIS 1.x | | CA-02 policy |
| 1.3 | Legacy authentication blocked | MCSB IM-6, CIS 1.x | | CA-03 policy |
| 1.4 | No standing Global Administrator / Owner | MCSB IM-7, CIS 1.x | | PIM eligible assignments |
| 1.5 | Two break-glass accounts exist, excluded from CA, sign-in alerted | MCSB IM-2, CIS 1.x | | Entra audit log |
| 1.6 | Guest access disabled or reviewed | MCSB IM-5 | | Entra external identities |
| 1.7 | Service principals use certificates, not secrets in code | MCSB IM-3 | | Key Vault / app registrations |
| 1.8 | RBAC assignments reviewed in the last 90 days | MCSB IM-1, CIS 1.x | | Access review record |

## 2. Network security (MCSB NS, CIS 6.x)

| # | Check | Control | Result | Evidence |
|---|---|---|---|---|
| 2.1 | No NSG rule allows 0.0.0.0/0 inbound on 22 or 3389 | MCSB NS-1, CIS 6.1, 6.2 | | `Get-AzSecurityPosture-Checklist.ps1` |
| 2.2 | No workload resource has a public IP | MCSB NS-2, CIS 6.x | | Portal / CLI inventory |
| 2.3 | Azure Firewall is the only egress path | MCSB NS-2 | | Route tables |
| 2.4 | Private endpoints for Storage and Key Vault | MCSB NS-4, CIS 3.x, 8.x | | Private endpoint list |
| 2.5 | NSG flow logs enabled on every NSG | MCSB LT-1, CIS 5.x | | Diagnostic settings |

## 3. Data protection (MCSB DP, CIS 3.x)

| # | Check | Control | Result | Evidence |
|---|---|---|---|---|
| 3.1 | Storage accounts require HTTPS-only | MCSB DP-3, CIS 3.1 | | Policy `audit-storage-secure-transfer` |
| 3.2 | Storage minimum TLS is 1.2 | MCSB DP-3 | | Checklist script |
| 3.3 | Blob public access disabled | MCSB DP-3, CIS 3.2 | | Checklist script |
| 3.4 | Public network access disabled on Storage and Key Vault | MCSB NS-4 | | Policy `audit-public-network-access` |
| 3.5 | Key Vault soft delete and purge protection enabled | MCSB DP-3 | | Key Vault properties |

## 4. Logging and monitoring (MCSB LT, CIS 5.x)

| # | Check | Control | Result | Evidence |
|---|---|---|---|---|
| 4.1 | Diagnostic settings send logs to Log Analytics for every in-scope resource | MCSB LT-1, CIS 5.x | | Policy `audit-diagnostic-settings` |
| 4.2 | Entra sign-in and audit logs collected | MCSB LT-1 | | Workspace query |
| 4.3 | Log retention is 90 days (lab) or per policy | MCSB LT-2, CIS 5.x | | Workspace settings |
| 4.4 | Defender for Cloud foundational CSPM enabled; secure score reviewed | MCSB (all), CIS 2.x | | Defender portal |
| 4.5 | Alert rules exist for break-glass sign-in and brute-force patterns | MCSB LT-4 | | Alert rule list |

## 5. Incident response (MCSB IR, NIST SP 800-61 Rev. 3)

| # | Check | Control | Result | Evidence |
|---|---|---|---|---|
| 5.1 | Incident response procedure documented | NIST SP 800-61 Rev. 3 | | `architecture/incident-response.md` |
| 5.2 | Evidence preservation steps defined (log export, disk snapshot) | NIST SP 800-61 Rev. 3 | | Same document |
| 5.3 | Authorisation boundaries documented (analyst vs approval-required actions) | MCSB IR-1 | | Same document |

## How to use this checklist

1. Work through each section in order; do not skip identity — it is the most common failure.
2. For every Fail, record the remediation and a date; re-check after remediation.
3. For every Not applicable, record why (e.g. "no SQL in the lab").
4. Keep completed checklists as evidence; they are the audit trail for the lab.
