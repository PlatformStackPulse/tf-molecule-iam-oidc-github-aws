# tf-molecule-iam-oidc-github-aws

Terraform molecule that creates an OIDC identity provider for GitHub Actions with an IAM role that trusts the provider, enabling keyless authentication from GitHub Actions workflows to AWS.

## Usage

```hcl
module "github_oidc" {
  source = "git::https://github.com/PlatformStackPulse/tf-molecule-iam-oidc-github-aws.git?ref=v1.0.0"

  namespace   = "psp"
  environment = "prod"
  name        = "github-deploy"

  github_subjects = [
    "repo:PlatformStackPulse/my-app:ref:refs/heads/main",
    "repo:PlatformStackPulse/my-app:environment:production"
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
