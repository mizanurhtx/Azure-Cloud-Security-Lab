# Network Security — Design Summary

This file is the entry point for the network-security area. The full design lives in `architecture/network-segmentation.md` (topology, NSG rule tables, design decisions).

## Summary

- Hub VNet `10.0.0.0/16`: Azure Firewall + Azure Bastion + private DNS.
- Workload VNet `10.1.0.0/16`: web `10.1.1.0/24`, app `10.1.2.0/24`, data `10.1.3.0/24`.
- Deny-by-default NSGs on every subnet; no public IPs on workload resources; no public RDP/SSH.
- Private endpoints for Storage and Key Vault.
- NSG flow logs and Firewall logs to the Log Analytics workspace.

## Checklist (quick reference)

- [ ] No NSG rule allows `0.0.0.0/0` inbound on ports 22 or 3389.
- [ ] No workload resource has a public IP.
- [ ] Azure Firewall is the only egress path from the workload VNet.
- [ ] Private endpoints exist for Storage and Key Vault.
- [ ] NSG flow logs are enabled on every NSG.
- [ ] Bastion is the only administrative access path.

All address ranges are RFC 1918 example ranges. See `assessments/cloud-security-assessment-checklist.md` for the full assessment.
