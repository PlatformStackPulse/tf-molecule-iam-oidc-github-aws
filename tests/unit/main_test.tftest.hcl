# Unit Tests for tf-molecule-iam-oidc-github-aws
#
# These tests use a mock AWS provider — no real AWS calls are made.
# Run with:      terraform test -test-directory=tests/unit
# Run verbose:   terraform test -test-directory=tests/unit -verbose
# Run specific:  terraform test -test-directory=tests/unit -run "creates_when_enabled"
#
# Assertions target plan-KNOWN values only (null-label id, the `enabled`
# flag, and input pass-throughs). Computed ARNs/IDs are unknown under a mock
# provider and are intentionally not asserted on.

mock_provider "aws" {}

variables {
  # null-label context (tf-label standard)
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # Module-required inputs
  github_subjects = [
    "repo:PlatformStackPulse/my-app:ref:refs/heads/main",
  ]

  inline_policy_json = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:PutObject", "s3:GetObject"]
      Resource = "arn:aws:s3:::eg-test-thing-bucket/*"
    }]
  })
}

# ---------------------------------------------------------------------------
# Test: module is enabled by default and wires the null-label context through
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = output.enabled == true
    error_message = "Module should be enabled by default (module.this.enabled)."
  }

  assert {
    condition     = module.this.id == "eg-test-thing"
    error_message = "null-label id should be namespace-stage-name (eg-test-thing)."
  }

  assert {
    condition     = data.aws_iam_policy_document.github_trust.statement[0].actions == toset(["sts:AssumeRoleWithWebIdentity"])
    error_message = "Trust policy must allow sts:AssumeRoleWithWebIdentity."
  }
}

# ---------------------------------------------------------------------------
# Test: input pass-through — subjects and audiences reach the trust policy
# ---------------------------------------------------------------------------
run "trust_policy_scopes_subjects_and_audiences" {
  command = plan

  variables {
    github_subjects = [
      "repo:PlatformStackPulse/my-app:ref:refs/heads/main",
      "repo:PlatformStackPulse/my-app:environment:production",
    ]
  }

  assert {
    condition     = contains(data.aws_iam_policy_document.github_trust.statement[0].condition[*].variable, "token.actions.githubusercontent.com:sub")
    error_message = "Trust policy must constrain the OIDC subject (sub) claim."
  }

  assert {
    condition     = contains(data.aws_iam_policy_document.github_trust.statement[0].condition[*].variable, "token.actions.githubusercontent.com:aud")
    error_message = "Trust policy must constrain the OIDC audience (aud) claim."
  }
}
