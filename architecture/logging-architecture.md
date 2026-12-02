# Logging Architecture

> **Lab status: design only.** No workspace was created. Verified against Microsoft Learn on 2026-12-01.

## Objective

Ensure every security-relevant event in the lab is collected in one place, retained long enough to investigate, and queryable with KQL.

## Architecture

```mermaid
flowchart TB
    subgraph SOURCES [Log sources]
        A[Entra sign-in & audit logs]
        B[Azure Activity log]
        C[Resource diagnostic logs]
        D[NSG flow logs]
        E[Azure Firewall logs]
        F[Defender for Cloud alerts]
    end
    SOURCES --> LAW[Log Analytics Workspace<br/>lab-law, East US 2]
    LAW --> KQL[KQL queries & workbooks]
    LAW --> SENT[Microsoft Sentinel — optional, not enabled in lab]
    LAW --> ALERT[Alert rules → email / webhook]
```

## Diagnostic settings

| Source | Destination | Categories collected | Retention |
|---|---|---|---|
| Entra ID sign-in logs | Log Analytics | SignInLogs, AuditLogs | 90 days (lab) |
| Azure Activity log | Log Analytics | Administrative, Security, Alert | 90 days |
| Key Vault | Log Analytics | AuditEvent | 90 days |
| Storage account | Log Analytics | StorageRead, StorageWrite, StorageDelete | 90 days |
| NSG flow logs | Log Analytics (via Traffic Analytics) | Flow logs | 90 days |
| Azure Firewall | Log Analytics | AzureFirewallApplicationRule, AzureFirewallNetworkRule, AzureFirewallDnsProxy | 90 days |

## Design decisions

| Decision | Rationale | Control mapping |
|---|---|---|
| One workspace for the whole lab | Single query surface; predictable cost at lab scale | MCSB LT-1, CIS 5.x |
| Diagnostic settings on every resource, not just the workspace | Resources do not log to a workspace by default — each needs an explicit diagnostic setting | MCSB LT-1 |
| 90-day retention in the lab | Enough for investigation practice; production typically needs 180 days+ for compliance | MCSB LT-2, CIS 5.x |
| No log export to a second region in the lab | Cost; note as a production gap (immutability / off-site copy) | MCSB LT-3 |

## Key KQL starting queries

```kusto
// Failed sign-ins in the last 24 hours
SigninLogs
| where TimeGenerated > ago(24h)
| where ResultType != 0
| summarize count() by UserPrincipalName, IPAddress
| order by count_ desc
```

```kusto
// Azure Firewall denied traffic
AZFWNetworkRule
| where TimeGenerated > ago(24h)
| where Action == "Deny"
| summarize count() by SourceIp, DestinationIp, DestinationPort
| order by count_ desc
```

## Limitations

- Diagnostic settings are per-resource and easy to miss — the assessment checklist in `assessments/` exists to catch gaps.
- 90-day retention is a lab choice, not a compliance recommendation.
- Microsoft Sentinel is shown as optional; it is not enabled or costed here.
