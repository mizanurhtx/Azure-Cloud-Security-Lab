#!/usr/bin/env python3
"""Validate the Azure Policy definitions in policies/.

Checks each JSON file is a usable policy definition: it parses as JSON,
has the policyDefinition $schema, a mode of All or Indexed, a policyRule
with if/then, a valid effect, details where the effect needs them
(auditIfNotExists / deployIfNotExists), a displayName, a name that
matches the filename, and every parameters('name') reference in the rule
defined in parameters.

Usage:
    python3 tools/policy_validate.py              # check policies/
    python3 tools/policy_validate.py policies/audit-diagnostic-settings.json

Exit code 0 when every file passes, 1 when any file fails. This validates
the definitions statically — it does not assign them in Azure.
"""
import argparse
import json
import os
import re
import sys

# Effects from the Azure Policy documentation.
VALID_EFFECTS = {
    "audit", "deny", "append", "auditIfNotExists",
    "deployIfNotExists", "modify", "disabled",
}
DETAILS_REQUIRED_EFFECTS = {"auditIfNotExists", "deployIfNotExists"}
VALID_MODES = {"All", "Indexed"}
PARAM_REF_RE = re.compile(r"parameters\('([^']+)'\)")

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def validate_policy(definition, filename):
    """Return a list of problems found in one parsed definition."""
    problems = []
    if not isinstance(definition, dict):
        return ["top level is not a JSON object"]
    schema = definition.get("$schema", "")
    if not isinstance(schema, str) or not schema.endswith("policyDefinition.json#"):
        problems.append(f"$schema is not a policyDefinition schema: {schema or '(missing)'}")
    mode = definition.get("mode")
    if not isinstance(mode, str) or mode not in VALID_MODES:
        problems.append(f"mode is not All or Indexed: {mode!r}")
    if not isinstance(definition.get("displayName"), str) or not definition["displayName"].strip():
        problems.append("displayName is missing or empty")
    name = definition.get("name", "")
    stem = os.path.splitext(os.path.basename(filename))[0]
    if not name:
        problems.append("name is missing")
    if name and name != stem:
        problems.append(f"name field '{name}' does not match filename '{stem}'")
    rule = definition.get("policyRule")
    if not isinstance(rule, dict):
        return problems + ["policyRule is missing or not an object"]
    if "if" not in rule:
        problems.append("policyRule is missing 'if'")
    elif not isinstance(rule["if"], dict) or not rule["if"]:
        problems.append("policyRule.if must be a nonempty object")
    then = rule.get("then")
    if not isinstance(then, dict):
        problems.append("policyRule is missing 'then' or it is not an object")
        return problems
    effect = then.get("effect")
    if not isinstance(effect, str) or effect not in VALID_EFFECTS:
        problems.append(f"unknown effect: {effect!r}")
    elif effect not in {"audit", "auditIfNotExists"}:
        problems.append("lab permits audit effects only")
    elif effect in DETAILS_REQUIRED_EFFECTS:
        details = then.get("details")
        if not isinstance(details, dict):
            problems.append(f"effect {effect} requires 'details'")
        else:
            if "type" not in details:
                problems.append(f"effect {effect} requires details.type")
            if "existenceCondition" not in details:
                problems.append(f"effect {effect} requires details.existenceCondition")
    referenced = set(PARAM_REF_RE.findall(json.dumps(rule)))
    parameters = definition.get("parameters", {})
    if not isinstance(parameters, dict):
        problems.append("parameters must be an object")
        parameters = {}
    defined = set(parameters)
    for param in sorted(referenced - defined):
        problems.append(f"parameters('{param}') is used but not defined")
    return problems


def load_policy(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def validate_files(paths):
    """Validate a list of policy files. Returns {path: [problems]} for failures."""
    failures = {}
    for path in paths:
        try:
            definition = load_policy(path)
        except Exception as exc:  # invalid JSON, unreadable file
            failures[path] = [f"could not parse as JSON: {exc}"]
            continue
        problems = validate_policy(definition, path)
        if problems:
            failures[path] = problems
    return failures


def collect_files(target):
    if os.path.isfile(target):
        return [target]
    return sorted(
        os.path.join(target, name)
        for name in os.listdir(target)
        if name.endswith(".json")
    )


def main(argv=None):
    parser = argparse.ArgumentParser(
        description="Validate Azure Policy definitions in policies/."
    )
    parser.add_argument(
        "target",
        nargs="?",
        default=os.path.join(REPO_ROOT, "policies"),
        help="policy file or directory to check (default: policies/)",
    )
    args = parser.parse_args(argv)
    files = collect_files(args.target)
    if not files:
        print(f"no .json files found under {args.target}")
        return 1
    failures = validate_files(files)
    for path in files:
        name = os.path.basename(path)
        if path in failures:
            print(f"FAIL {name}")
            for problem in failures[path]:
                print(f"     - {problem}")
        else:
            print(f"OK   {name}")
    print(f"{len(files) - len(failures)}/{len(files)} policies passed")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
