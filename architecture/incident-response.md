# Cloud Security Incident Response

> **Lab status: design only.** This is a procedure document, not a record of a real incident. It aligns with NIST SP 800-61 Rev. 3 phases and the SOC playbooks in Project 1 of this portfolio.

## Objective

Define how a cloud security incident in the lab tenant is handled, from detection to lessons learned.

## Workflow

```mermaid
flowchart TB
    DET[Detection: Defender alert /<br/>KQL rule / user report]
    DET --> TRI[Triage: severity & scope]
    TRI --> CON[Containment]
    CON --> ERA[Eradication]
    ERA --> REC[Recovery]
    REC --> LL[Lessons learned]
    TRI -.->|Evidence at every step| EV[Preserve logs & snapshots]
```

## Phases

### 1. Detection and triage

- Confirm the alert is real: check the sign-in log, Activity log, and Defender for Cloud for corroboration.
- Classify severity using the same matrix as Project 1 (Critical / High / Medium / Low).
- Open an incident record with a timeline from the start — do not reconstruct it later.

### 2. Containment (requires authorisation)

Analyst-may-do-alone: revoke user sessions (`Revoke-MgUserSignInSession` in Microsoft Graph PowerShell, or 'Revoke sessions' in the Entra portal), enable/disable a Conditional Access policy in report-only mode, snapshot a disk for forensics.

Requires approval: disabling a user account, isolating a VM (NSG deny-all), deleting resources, changing firewall rules.

### 3. Eradication

- Remove the persistence mechanism: revoke tokens, remove malicious app registrations, rotate compromised credentials and service-principal certificates.
- Remove any unauthorised RBAC assignments or Conditional Access exclusions.

### 4. Recovery

- Restore from known-good state; re-enable services in dependency order.
- Monitor the affected identities and resources for 7 days after recovery.

### 5. Evidence preservation

- Export relevant logs from Log Analytics before retention expires.
- Snapshot disks before any rebuild; never investigate on the original disk.
- Record the chain of custody: who collected what, when, and where it is stored.

### 6. Lessons learned

- What detection fired, how long each phase took, what control failed, and what changes (policy, alert, training) prevent recurrence.

## Cloud-specific considerations

| Issue | Guidance |
|---|---|
| Shared responsibility | Microsoft secures the cloud; the lab secures its configuration, identities, and data |
| Ephemeral resources | Logs must be centralised — a deleted VM's local logs are gone |
| API-driven attacks | The Activity log is the audit trail; review it, not just the portal |
| Cost of an incident | An attacker can spin up expensive resources; set subscription spending alerts and Defender for Cloud recommendations as early warning |
