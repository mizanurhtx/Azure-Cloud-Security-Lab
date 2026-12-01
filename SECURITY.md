# Security Policy

## Supported versions

| Version | Supported |
|---|---|
| 1.0.x | Yes |

## Reporting a vulnerability

Report security issues by opening a GitHub issue with the label `security`, or by contacting the repository owner through GitHub.

## Scope and design notes

- This repository is **design and documentation only**. No Azure resources were deployed and no tenant was accessed.
- No real tenant IDs, subscription IDs, credentials, client secrets, or personal data appear anywhere in this repository. Placeholders such as `<subscription-id>` are used throughout.
- All Azure Policy definitions use **audit** effect only. They cannot block, deny, or modify resources.
- Infrastructure-as-Code examples use secure defaults (TLS 1.2 minimum, HTTPS-only storage, public network access disabled) and must be validated with `terraform validate` / `az bicep build` before any use.
- Never deploy paid Azure resources from this repository without explicit approval and a cost estimate from the Azure Pricing Calculator.
- The PowerShell checklist script is read-only: it queries Azure resources and reports findings; it makes no changes.
