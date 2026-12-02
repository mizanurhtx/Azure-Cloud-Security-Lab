#!/usr/bin/env python3
"""Validate the Azure Policy definitions in policies/.

What this checks:
  - Every policy JSON file in policies/ parses as JSON.
  - Each definition has the fields an Azure Policy definition needs
    (name, displayName, mode, policyRule) and uses an audit-only effect,
    so a definition here can never block or change a resource.

What this does NOT check:
  - Deployment. No Azure tenant was accessed and nothing was deployed.
    Terraform and Bicep examples are validated separately in CI
    (terraform fmt / terraform validate); see TESTING.md.

Usage:
    python tools/validate.py
Exit code 0 when every policy validates, 1 otherwise.
"""

import json
import os
import sys

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
POLICIES_DIR = os.path.join(BASE, "policies")

REQUIRED_FIELDS = ["name", "displayName", "mode", "policyRule"]

# Audit-only effects. Both audit and auditIfNotExists only report — neither
# blocks, denies, or changes a resource.
AUDIT_EFFECTS = {"audit", "auditIfNotExists"}


def main():
    files = sorted(f for f in os.listdir(POLICIES_DIR) if f.endswith(".json"))
    if len(files) != 3:
        print(f"FAIL: expected 3 policy definitions in policies/, "
              f"found {len(files)}")
        return 1

    for name in files:
        path = os.path.join(POLICIES_DIR, name)
        try:
            with open(path, encoding="utf-8") as f:
                policy = json.load(f)
        except json.JSONDecodeError as e:
            print(f"FAIL {name}: JSON parse error: {e}")
            return 1
        for field in REQUIRED_FIELDS:
            if field not in policy:
                print(f"FAIL {name}: missing required field '{field}'")
                return 1
        effect = policy.get("policyRule", {}).get("then", {}).get("effect")
        if effect not in AUDIT_EFFECTS:
            print(f"FAIL {name}: effect is '{effect}', expected an audit-only "
                  f"effect (audit or auditIfNotExists)")
            return 1
        print(f"OK   {name} ({policy['displayName']}, effect: {effect})")

    print("\nAll 3 policy definitions parse and are audit-only.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
