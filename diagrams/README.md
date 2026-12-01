# Diagrams

All architecture diagrams in this lab are written in **Mermaid** and embedded directly in the architecture documents, where they render natively on GitHub. They are not duplicated here as separate files, so there is exactly one source of truth per diagram.

| Diagram | Location |
|---|---|
| Landing-zone hierarchy (management group → subscriptions → hub/spoke) | `architecture/landing-zone.md` |
| Identity architecture (Entra ID → MFA → Conditional Access → PIM) | `architecture/identity-architecture.md` |
| Network segmentation (firewall → web/app/data tiers) | `architecture/network-segmentation.md` |
| Logging architecture (sources → Log Analytics → KQL/Sentinel) | `architecture/logging-architecture.md` |
| Security monitoring flow (telemetry → triage → response) | `architecture/monitoring-flow.md` |
| Cloud incident response workflow | `architecture/incident-response.md` |
| High-level architecture (Entra ID, hub, spoke, Log Analytics, Defender) | `README.md` section 5 |

Every diagram depicts only functionality described in the same document — no diagram shows a deployed resource, because nothing was deployed.
