# Microsoft Defender for Cloud

> Design document describing what Defender for Cloud provides and how the lab uses it. No Defender plan was enabled and no tenant was accessed. Verified against Microsoft Learn on 2026-12-01.

## What Defender for Cloud is

Defender for Cloud is Microsoft's cloud security posture management (CSPM) and cloud workload protection (CWP) service. It has two parts:

1. **CSPM (free, foundational):** continuously assesses resources against the Microsoft Cloud Security Benchmark (MCSB) and CIS benchmarks, and produces a **secure score** with recommendations.
2. **Defender plans (paid, per-resource):** workload protection — Defender for Servers, Defender for Storage, Defender for Key Vault, Defender for SQL, Defender for Containers, and others. Each plan is enabled per subscription and billed per resource.

## Plans relevant to the lab

| Plan | What it protects | Lab decision |
|---|---|---|
| Foundational CSPM | All resources — posture assessment | Enable (free) |
| Defender for Servers (P2) | VMs — EDR, vulnerability assessment, just-in-time VM access | Enable only if a VM is deployed; otherwise note as not applicable |
| Defender for Storage | Storage accounts — malware scanning, sensitive-data detection | Enable if the lab storage holds anything beyond samples |
| Defender for Key Vault | Key Vault — anomalous access detection | Enable (low cost at lab scale) |
| Defender for SQL | SQL databases | Not applicable — no SQL in the lab |

**Cost warning:** Defender plans are paid per resource per month. Do not enable them without checking current pricing on the [Azure pricing page for Defender for Cloud](https://azure.microsoft.com/pricing/details/defender-for-cloud/) and getting approval. The lab is fully usable with foundational CSPM only.

## How the lab uses it

1. **Secure score** — reviewed weekly; the goal is to understand each recommendation, not to chase 100%. Some recommendations (e.g. enabling a paid plan) are intentionally declined and documented.
2. **Recommendations** — each one maps to a control; the assessment checklist in `assessments/` records which are accepted, remediated, or declined with a reason.
3. **Regulatory compliance dashboard** — the MCSB and CIS benchmark views show which controls pass or fail; use them as the evidence base for the assessment checklist.
4. **Alerts** — Defender alerts (e.g. suspicious sign-in, anomalous storage access) flow to the Log Analytics workspace and into the monitoring flow in `architecture/monitoring-flow.md`.

## What Defender for Cloud is not

- It is not a SIEM — it does not replace Log Analytics / Sentinel for log correlation.
- It is not an EDR for every workload — Defender for Servers P2 includes Microsoft Defender for Endpoint integration for servers, but endpoints outside Azure need their own EDR (see Project 1 playbooks).
- A high secure score does not mean the environment is secure — it measures configuration against benchmarks, not whether an attacker can get in.

## Control mapping

- MCSB: all domains (Defender for Cloud assesses against the MCSB by default)
- CIS Benchmarks: CIS Azure Foundations Benchmark v2.0
- NIST SP 800-53 Rev. 5: CA-7 (continuous monitoring), RA-5 (vulnerability monitoring)
