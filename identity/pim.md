# Privileged Identity Management (PIM)

> Design document. PIM requires Microsoft Entra ID P2 licensing; the lab design assumes P2 is available for privileged roles. No tenant was configured. Verified against Microsoft Learn on 2026-12-01.

## Objective

Eliminate standing privileged access. Every privileged role is **eligible**, never **active**, and activation is time-limited, justified, and MFA-gated.

## Eligible roles in the lab

| Role | Eligible holders | Max activation | Approval required |
|---|---|---|---|
| Global Administrator | Lab owner | 4 hours | Yes — second admin |
| Privileged Role Administrator | Lab owner | 4 hours | Yes |
| Security Administrator | Security lead | 8 hours | No (MFA + justification) |
| User Access Administrator | Lab owner | 4 hours | Yes |
| Owner (Azure RBAC, subscription) | Lab owner | 4 hours | Yes |
| Contributor (Azure RBAC, workload RG) | Lab engineer | 8 hours | No (MFA + justification) |

## Activation settings

- **Require MFA on activation:** yes, for every role.
- **Require justification:** yes, free-text reason recorded in the audit log.
- **Require approval:** yes for Global Administrator, Privileged Role Administrator, User Access Administrator, and Owner.
- **Maximum activation duration:** 4 hours for directory roles, 8 hours for resource roles.
- **Require ticket information:** recommended — link the change ticket in the justification.

## Access reviews

| Review | Frequency | Reviewer |
|---|---|---|
| Eligible role assignments | Quarterly | Lab owner |
| Active role assignments (should be none) | Monthly | Lab owner |
| Break-glass account usage | After every sign-in | Security lead |

## What PIM does not do

- PIM does not remove the need for Conditional Access — an activated admin still signs in under CA policies.
- PIM does not protect service principals — those are governed by RBAC scope and certificate expiry, not PIM.
- PIM requires P2 licensing; without it, the fallback is manual, time-boxed role assignment with a calendar reminder to remove it — documented here as a fallback, not a recommendation.

## Control mapping

- MCSB IM-7 (privileged access management)
- CIS Benchmark v2.0: 1.x (Identity and Access Management — privileged access)
- NIST SP 800-53 Rev. 5: AC-2(7), AC-6(7) (least privilege, privileged access)
