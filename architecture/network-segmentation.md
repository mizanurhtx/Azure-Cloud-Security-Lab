# Network Segmentation

> **Lab status: design only.** All address ranges are RFC 1918 example ranges. No resources were deployed. Verified against Microsoft Learn on 2026-12-01.

## Objective

Segment the lab network so a compromise in one tier cannot move laterally to another without crossing a controlled inspection point.

## Topology

```mermaid
flowchart LR
    INT[Internet] --> FW[Azure Firewall<br/>10.0.0.0/16 hub]
    FW --> WEB[Web subnet<br/>10.1.1.0/24]
    FW --> APP[App subnet<br/>10.1.2.0/24]
    FW --> DATA[Data subnet<br/>10.1.3.0/24]
    WEB --> APP
    APP --> DATA
    DATA -.->|no outbound| INT
```

| VNet | Range | Purpose |
|---|---|---|
| Hub | 10.0.0.0/16 | Azure Firewall, Azure Bastion, private DNS |
| Workload | 10.1.0.0/16 | Application tiers |
| Web subnet | 10.1.1.0/24 | Public-facing tier (behind firewall only) |
| App subnet | 10.1.2.0/24 | Application servers, no internet egress |
| Data subnet | 10.1.3.0/24 | Storage / databases, private endpoints only |

## NSG design

Network Security Groups apply per subnet. Rules are evaluated in priority order (lowest first). Default posture is **deny all inbound** except what is listed.

### Web subnet NSG (`nsg-web`)

| Priority | Direction | Source | Destination | Port | Action | Notes |
|---|---|---|---|---|---|---|
| 100 | Inbound | Azure Firewall (10.0.0.0/16) | 10.1.1.0/24 | 443 | Allow | Only via firewall |
| 200 | Inbound | AzureLoadBalancer | 10.1.1.0/24 | 443 | Allow | Health probes |
| 100 | Outbound | 10.1.1.0/24 | 10.1.2.0/24 | 443 | Allow | To app tier |
| 200 | Outbound | 10.1.1.0/24 | Internet | 443 | Allow | Patch / package updates only |

### App subnet NSG (`nsg-app`)

| Priority | Direction | Source | Destination | Port | Action | Notes |
|---|---|---|---|---|---|---|
| 100 | Inbound | 10.1.1.0/24 | 10.1.2.0/24 | 443 | Allow | From web tier only |
| 100 | Outbound | 10.1.2.0/24 | 10.1.3.0/24 | 443 | Allow | To data tier |
| 200 | Outbound | 10.1.2.0/24 | Internet | — | Deny | No direct internet |

### Data subnet NSG (`nsg-data`)

| Priority | Direction | Source | Destination | Port | Action | Notes |
|---|---|---|---|---|---|---|
| 100 | Inbound | 10.1.2.0/24 | 10.1.3.0/24 | 443 | Allow | From app tier only |
| 100 | Outbound | 10.1.3.0/24 | Internet | — | Deny | Private endpoints only |

## Design decisions

| Decision | Rationale | Control mapping |
|---|---|---|
| Deny-by-default NSGs on every subnet | Least privilege at the network layer; explicit allow-listing | MCSB NS-1, CIS 6.x |
| No public IPs on workload resources | Removes direct internet exposure | MCSB NS-2, CIS 6.x |
| Azure Firewall as the single egress point | Central inspection and logging of outbound traffic | MCSB NS-2 |
| Private endpoints for Storage and Key Vault | Data-plane traffic never traverses the public internet | MCSB NS-4, CIS 3.x, 8.x |
| Azure Bastion in the hub for admin access | No public RDP (3389) or SSH (22) | MCSB NS-1, CIS 7.1 |
| NSG flow logs enabled to Log Analytics | Evidence for incident investigation | MCSB LT-1, CIS 5.x |

## Limitations

- NSG rules are stateless filters, not a replacement for host firewalls or EDR.
- Azure Firewall in this design is a lab-scale choice; a production design would add forced tunnelling, TLS inspection policy review, and threat-intelligence-based filtering.
- Address ranges are examples — a real deployment must check for overlap with any on-premises network before peering.
