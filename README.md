# Azure and Entra ID Security Lab

An Azure landing-zone reference design with identity controls, network segmentation, diagnostic logging, and audit-only Azure Policy examples.

## Validate without a subscription

From the repository root run `python tools/policy_validate.py`. Expect three passing policies. To practice a failed change, copy the policies into a temporary directory, change an `audit` effect to `deny` in one copy and run the validator against that directory. It should return 1 with an audit-only error.

With the Azure CLI installed, run `az bicep build --file bicep/main.bicep --stdout`. The subscription template creates a resource group and targets it with a [storage module](bicep/storage.bicep). Compilation produces a template without provisioning resources. Review [subscription scope](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/deploy-to-subscription) and [Bicep build](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/bicep-cli) for details. The Terraform and Bicep examples are separate exercises.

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
