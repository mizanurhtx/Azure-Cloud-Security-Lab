"""Tests for tools/policy_validate.py."""
import copy
import json
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "tools"))

import policy_validate

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
POLICIES_DIR = os.path.join(REPO_ROOT, "policies")


def load_real(name):
    with open(os.path.join(POLICIES_DIR, name), encoding="utf-8") as f:
        return json.load(f)


def test_real_policies_pass():
    files = policy_validate.collect_files(POLICIES_DIR)
    assert len(files) == 3
    assert policy_validate.validate_files(files) == {}


def test_audit_policy_passes():
    problems = policy_validate.validate_policy(
        load_real("audit-public-network-access.json"),
        "audit-public-network-access.json",
    )
    assert problems == []


def test_bad_effect_reported():
    definition = load_real("audit-public-network-access.json")
    definition["policyRule"]["then"]["effect"] = "block"
    problems = policy_validate.validate_policy(
        definition, "audit-public-network-access.json"
    )
    assert "unknown effect: 'block'" in problems


def test_missing_policy_rule_reported():
    definition = load_real("audit-storage-secure-transfer.json")
    del definition["policyRule"]
    problems = policy_validate.validate_policy(
        definition, "audit-storage-secure-transfer.json"
    )
    assert "policyRule is missing or not an object" in problems


def test_undefined_parameter_reported():
    definition = load_real("audit-diagnostic-settings.json")
    definition["parameters"] = {}
    problems = policy_validate.validate_policy(
        definition, "audit-diagnostic-settings.json"
    )
    assert any("logAnalyticsWorkspaceId" in p and "not defined" in p
               for p in problems)


def test_audit_if_not_exists_without_details_reported():
    definition = load_real("audit-diagnostic-settings.json")
    del definition["policyRule"]["then"]["details"]
    problems = policy_validate.validate_policy(
        definition, "audit-diagnostic-settings.json"
    )
    assert "effect auditIfNotExists requires 'details'" in problems


def test_name_filename_mismatch_reported():
    definition = load_real("audit-storage-secure-transfer.json")
    problems = policy_validate.validate_policy(definition, "renamed.json")
    assert any("does not match filename 'renamed'" in p for p in problems)


def test_invalid_json_reported(tmp_path):
    bad = tmp_path / "broken.json"
    bad.write_text("{ not json")
    failures = policy_validate.validate_files([str(bad)])
    assert str(bad) in failures
    assert any("could not parse as JSON" in p for p in failures[str(bad)])


def test_malformed_property_types_have_actionable_errors():
    filename = "audit-public-network-access.json"
    definition = load_real(filename)
    definition.update({"$schema": None, "mode": [], "parameters": [1]})
    definition["policyRule"]["then"]["effect"] = {}
    errors = policy_validate.validate_policy(definition, filename)
    for field in ("$schema", "mode", "parameters", "effect"):
        assert any(field in error for error in errors)


def test_non_audit_policy_is_rejected():
    filename = "audit-public-network-access.json"
    definition = load_real(filename)
    definition["policyRule"]["then"]["effect"] = "deny"
    assert "lab permits audit effects only" in policy_validate.validate_policy(definition, filename)
