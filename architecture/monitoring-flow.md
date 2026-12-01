# Security Monitoring Flow

> **Lab status: design only.** No alerts were configured. Verified against Microsoft Learn on 2026-12-01.

## Objective

Describe how a security signal in the lab becomes a reviewed, documented outcome — and where a human must decide.

## Flow

```mermaid
flowchart LR
    SRC[Telemetry: Entra, Activity log,<br/>Firewall, NSG, Defender] --> DFC[Defender for Cloud<br/>CSPM + alerts]
    SRC --> LAW[Log Analytics]
    LAW --> RULES[KQL alert rules]
    DFC --> QUEUE[Alert queue]
    RULES --> QUEUE
    QUEUE --> TRIAGE[Analyst triage]
    TRIAGE -->|True positive| IR[Incident response<br/>see incident-response.md]
    TRIAGE -->|False positive| TUNE[Tune rule / document]
    TRIAGE -->|Needs escalation| ESC[Escalate to cloud admin]
```

## Monitoring layers

| Layer | What it catches | Tool |
|---|---|---|
| Identity | Impossible travel, leaked credentials, MFA fatigue patterns | Entra sign-in logs + Identity Protection (P2) |
| Configuration | Public storage, missing MFA, open NSG rules | Defender for Cloud CSPM / secure score |
| Network | Denied egress, unusual ports, scanning | Firewall + NSG flow logs |
| Resource | Unusual VM behaviour, suspicious processes | Defender for Servers (P2, if enabled) |

## Alert rules (design — not deployed)

| Alert | Source | Severity | Response |
|---|---|---|---|
| Break-glass account sign-in | Entra sign-in log | High | Investigate immediately; confirm authorised |
| 5+ failed sign-ins in 10 min for one user | KQL on SigninLogs | Medium | Check for brute force; see Project 2 detection |
| Public network access enabled on Storage | Defender for Cloud recommendation | Medium | Remediate: disable public access, use private endpoint |
| NSG rule allowing 0.0.0.0/0 inbound on 22/3389 | Defender for Cloud | High | Remove rule; use Bastion |
| New Global Administrator assignment | Activity log / audit | High | Confirm via PIM approval record |

## Human-in-the-loop

No automated remediation is designed into this lab. Every alert requires analyst triage; automated actions (such as disabling an account) are deliberately out of scope because they can cause outages and destroy evidence. Automation is discussed, with its guardrails, in Project 6 of this portfolio.
