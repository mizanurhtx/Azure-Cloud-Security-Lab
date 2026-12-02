# Diagnostic Logging

> Design document. No diagnostic settings were created. Verified against Microsoft Learn on 2026-12-01.

## Objective

Make sure every resource in the lab sends its logs to the central Log Analytics workspace, so an investigation never depends on logs that were never collected.

## What must be enabled

| Resource | Diagnostic setting | Categories |
|---|---|---|
| Microsoft Entra ID | Diagnostic setting → Log Analytics | `SignInLogs`, `AuditLogs`, `NonInteractiveUserSignInLogs` |
| Subscription (Activity log) | Diagnostic setting → Log Analytics | `Administrative`, `Security`, `Alert`, `Policy` |
| Key Vault | Diagnostic setting → Log Analytics | `AuditEvent` |
| Storage account | Diagnostic setting → Log Analytics | `StorageRead`, `StorageWrite`, `StorageDelete` |
| Azure Firewall | Diagnostic setting → Log Analytics | `AzureFirewallApplicationRule`, `AzureFirewallNetworkRule`, `AzureFirewallDnsProxy` |
| NSGs | Flow logs → Log Analytics (Traffic Analytics) | Flow logs, version 2 |
| Virtual machines | Azure Monitor Agent → Data Collection Rule | Syslog / Windows Event Log (Security, System) |

## Common gaps to check

1. **Diagnostic settings are per-resource.** Creating a workspace does not collect anything by itself — each resource needs its own setting. Use Azure Policy (`policies/audit-diagnostic-settings.json`) to audit for missing settings.
2. **Entra diagnostic settings are tenant-level** and configured in Microsoft Entra ID → Monitoring & reports → Diagnostic settings, not in the Azure portal resource blade.
3. **NSG flow logs need a storage account** as well as the Log Analytics destination; Traffic Analytics is the Log Analytics integration.
4. **Retention is a workspace setting**, not a per-resource setting — 90 days in the lab (see `architecture/logging-architecture.md`).

## Verification

Use `powershell/Get-AzSecurityPosture-Checklist.ps1` — it checks which resources in a subscription have diagnostic settings and reports gaps. It is read-only and makes no changes.
