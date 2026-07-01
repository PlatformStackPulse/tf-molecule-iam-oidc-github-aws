# tf-molecule-iam-oidc-github-aws

Terraform molecule that creates a GitHub Actions OIDC identity provider plus a trusting IAM role, enabling keyless (no long-lived access keys) authentication from GitHub Actions workflows to AWS.

## Features

- **OIDC provider** for `token.actions.githubusercontent.com`, with configurable audiences (`client_id_list`) and certificate thumbprints (`thumbprint_list`).
- **IAM role** with a web-identity trust policy scoped to your repositories/branches/environments via `github_subjects` (`sts:AssumeRoleWithWebIdentity`, `StringLike` on `sub`, `StringEquals` on `aud`).
- **Inline role policy** driven entirely by the `inline_policy_json` you pass (validated as parseable JSON).
- **Configurable role behaviour** — `role_description` and `max_session_duration`.
- **null-label context** (`namespace` / `stage` / `name` / `tags` / `enabled`) for consistent naming and tagging, with an `enabled` switch to toggle the whole molecule off.
- Composed from published PlatformStackPulse atoms (OIDC provider, IAM role, IAM role policy), each SHA-pinned.

## Usage

```hcl
module "github_oidc" {
  source = "git::https://github.com/PlatformStackPulse/tf-molecule-iam-oidc-github-aws.git?ref=v1.0.0"

  namespace = "psp"
  stage     = "prod"
  name      = "github-deploy"

  github_subjects = [
    "repo:PlatformStackPulse/my-app:ref:refs/heads/main",
    "repo:PlatformStackPulse/my-app:environment:production",
  ]

  inline_policy_json = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:PutObject", "s3:GetObject"]
      Resource = "arn:aws:s3:::my-bucket/*"
    }]
  })
}
```

<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->

## Tests

Unit tests use a mock AWS provider (no credentials, no AWS calls) and assert on
plan-known values such as the null-label `id`, the `enabled` flag, and the
generated trust-policy actions.

```bash
# Unit tests (mock provider — safe to run anywhere)
terraform init -backend=false
terraform test -test-directory=tests/unit

# Integration tests (require real AWS credentials)
terraform test -test-directory=tests/integration

# Or via the Makefile
make test-unit
make test-integration
```
