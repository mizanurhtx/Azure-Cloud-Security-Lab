# Azure Landing Zone — Design

> **Lab status: design and static validation only.** No Azure resources were deployed, no tenant was accessed, and no subscription is required to use this repository. All identifiers are placeholders such as `<subscription-id>`. Verified against Microsoft Learn on 2026-12-01.

## Objective

Design a secure, small-scale Azure landing zone for a lab environment: one management-group hierarchy, one hub virtual network, one workload spoke, and centralised logging. The design follows the Microsoft Cloud Adoption Framework (CAF) landing-zone concept at a scale appropriate for a single-engineer lab, not an enterprise estate.

## Architecture

```mermaid
flowchart TB
    MG[Management Group: lab-mg]
    SUB_HUB[Subscription: hub-connectivity<br/><subscription-id>]
    SUB_WL[Subscription: workload<br/><subscription-id>]
    MG --> SUB_HUB
    MG --> SUB_WL
    subgraph HUB [Hub VNet 10.0.0.0/16]
        FW[Azure Firewall]
        BAS[Azure Bastion]
        DNS[Private DNS zones]
    end
    subgraph SPOKE [Workload VNet 10.1.0.0/16]
        WEB[Web subnet 10.1.1.0/24]
        APP[App subnet 10.1.2.0/24]
        DATA[Data subnet 10.1.3.0/24]
    end
    SPOKE --> HUB
    HUB --> LAW[Log Analytics Workspace]
    SPOKE --> LAW
```

## Design decisions

| Decision | Rationale | Control mapping |
|---|---|---|
| Separate hub and workload subscriptions | Blast-radius isolation; policy can differ per subscription | MCSB IM-1, CIS 1.x |
| Hub-and-spoke networking, no direct internet on spokes | All egress inspected by Azure Firewall | MCSB NS-2, CIS 6.x |
| Azure Bastion for admin access, no public RDP/SSH | Removes exposed management ports | MCSB NS-1, CIS 7.1 |
| Private endpoints for PaaS (Storage, Key Vault) | Keeps data-plane traffic off the public internet | MCSB NS-4, CIS 3.x, 8.x |
| Single Log Analytics workspace for the lab | One place to query; cost-predictable at lab scale | MCSB LT-1, CIS 5.x |
| Microsoft Entra ID as the only identity provider | No local accounts on resources; MFA enforced (see `identity/`) | MCSB IM-6, CIS 1.x |

## What is deliberately out of scope

- ExpressRoute / VPN gateway (no on-premises network in this lab).
- Azure Virtual WAN (enterprise scale; not needed for one hub).
- Multi-region deployment (cost and complexity; the lab is single-region, East US 2 as an example — change the `location` variable in `terraform/main.tf`).

## Cost note

**$0 while nothing is deployed.** If this design is ever deployed, estimate it first with the [Azure Pricing Calculator](https://azure.microsoft.com/pricing/calculator/) and deploy only with explicit approval. The Terraform example in `terraform/` is not applied in this lab.
