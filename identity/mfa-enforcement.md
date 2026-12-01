# MFA Enforcement

> Design document. No tenant was configured. Verified against Microsoft Learn on 2026-12-01.

## Objective

Require phishing-resistant multi-factor authentication for every sign-in to the lab tenant, with no exceptions except two monitored break-glass accounts.

## Design

| Group | MFA method | Notes |
|---|---|---|
| Admin accounts | FIDO2 security key (primary) + Microsoft Authenticator push (backup) | Phishing-resistant where possible |
| Standard users | Microsoft Authenticator push (number matching) | Number matching must be enabled — plain push approvals are vulnerable to MFA fatigue |
| Break-glass accounts | FIDO2 security key, stored offline | Excluded from the MFA Conditional Access policy by design; every sign-in alerts |
| Service principals / managed identities | Not applicable | Machine identities do not use MFA; they use certificates and are scoped by RBAC |

## Enforcement mechanism

MFA is enforced by Conditional Access policy `CA-01-Require-MFA-All-Users` (see `conditional-access.md`), not by per-user MFA settings. Per-user MFA is the legacy control and must not be mixed with Conditional Access — Microsoft documents that the two can conflict.

## Settings that must be enabled

- **Number matching** for Authenticator push notifications (prevents MFA fatigue / push phishing).
- **Additional context** in push notifications (shows the app and location requesting sign-in).
- **Block legacy authentication** — legacy protocols (IMAP, POP, SMTP AUTH) cannot do MFA; the policy `CA-03-Block-Legacy-Auth` blocks them (see `conditional-access.md`).
- **Disable SMS as an MFA method** in the lab — SMS is phishable and SIM-swappable; Authenticator and FIDO2 are the approved methods.

## Failure modes

| Failure | Handling |
|---|---|
| User loses authenticator | Admin performs a temporary MFA reset after verifying identity out-of-band; re-registration required at next sign-in |
| Conditional Access misconfiguration locks everyone out | Break-glass accounts (excluded from CA) recover access; changes are made in report-only mode first |
| MFA fatigue attack (repeated pushes) | Number matching blocks accidental approval; repeated pushes are an alert, not a user problem — investigate the source |

## Control mapping

- MCSB IM-6 (multifactor authentication)
- CIS Benchmark v2.0: 6.1 (MFA for all users), 6.2 (MFA for administrative users)
- NIST SP 800-53 Rev. 5: IA-2 (identification and authentication)
