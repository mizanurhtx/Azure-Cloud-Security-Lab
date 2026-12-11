# Azure and Entra ID Security Lab

An Azure landing-zone reference design with identity controls, network segmentation, diagnostic logging, and audit-only Azure Policy examples.

## Walkthrough

Review the [Terraform example](terraform/main.tf) and the [diagnostic settings policy](policies/audit-diagnostic-settings.json). Run the policy validator, then use the [identity guidance](identity/) to assess how administrative access would be staged and reviewed.

Run these commands from the repository root with a Python virtual environment active.

```bash
python -m pip install -r requirements-dev.txt
python tools/policy_validate.py policies/audit-diagnostic-settings.json
```

## Validation and scope

The repository includes local policy checks. Live policy assignment, tenant configuration, and control effectiveness require separate verification in a test subscription.

[Testing notes](TESTING.md) · [CI runs](https://github.com/mizanurhtx/Azure-Cloud-Security-Lab/actions) · [Sources](SOURCES.md) · [License](LICENSE)
