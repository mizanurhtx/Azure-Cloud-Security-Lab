# Conditional Access — Policy Design

> **Design specifications, not tenant exports.** These policies are described so they can be recreated in any tenant. Nothing here was exported from a real tenant. Verified against Microsoft Learn on 2026-12-01.

## Policy set

| ID | Name | Users | Conditions | Access controls |
|---|---|---|---|---|
| CA-01 | Require MFA for all users | All users (except break-glass) | All cloud apps, all locations, all platforms | Grant: require MFA |
| CA-02 | Require compliant device for admin roles | Directory roles: Global Administrator, Privileged Role Administrator, Security Administrator | All cloud apps | Grant: require MFA + require compliant device |
| CA-03 | Block legacy authentication | All users | Client apps: Exchange ActiveSync, IMAP, POP, SMTP, other legacy clients | Block |
| CA-04 | Block sign-ins from high-risk users | All users | Sign-in risk: High (Identity Protection) | Block |
| CA-05 | Require password change for medium-risk sign-ins | All users | Sign-in risk: Medium | Grant: require password change + MFA |
| CA-06 | Block access from non-trusted locations for admins | Directory roles: all privileged roles | Locations: any location not in named trusted locations | Block |
| CA-07 | Require MFA for Azure management | All users | Cloud apps: Microsoft Azure Management | Grant: require MFA |

## Rules for creating these policies

1. **Report-only first.** Every policy runs in report-only mode for at least 7 days; review the report-only results in the Entra sign-in log before enforcing.
2. **Exclude break-glass accounts** from every policy, including CA-01 — and document the exclusion. Break-glass accounts are monitored instead (alert on any sign-in).
3. **Never exclude "all users" from CA-01** for convenience; exclusions are the most common cause of a bypass.
4. **Test with a test user** in each role before enforcing CA-02 and CA-06.
5. **Document every exclusion** with a reason and an expiry date.

## Named locations (lab)

| Location | Definition |
|---|---|
| Trusted — Lab office | Example public IP range `203.0.113.0/24` (RFC 5737 documentation range — replace with the real office egress IP) |
| All other locations | Untrusted by default |

## Control mapping

- MCSB IM-6, IM-7
- CIS Benchmark v2.0: 1.x (Identity and Access Management — MFA, Conditional Access, legacy-auth blocking)
- NIST SP 800-53 Rev. 5: AC-2, IA-2
