# -----------------------------------------------------
# Molecule: IAM OIDC GitHub Actions
# Creates an OIDC provider for GitHub Actions with an IAM role
# that trusts the provider, and an inline policy for permissions.
# -----------------------------------------------------

module "oidc_provider" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-iam-openid-connect-provider-aws.git?ref=77e6c1b89331ed1cbcf8f69c5399a0f79db46dc0"

  context         = module.this.context
  url             = var.oidc_url
  client_id_list  = var.client_id_list
  thumbprint_list = var.thumbprint_list
}

module "role" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-iam-role-aws.git?ref=c6bc7003dc846b588c7334180f80217a3bad08f1"

  context              = module.this.context
  assume_role_policy   = data.aws_iam_policy_document.github_trust.json
  description          = var.role_description
  max_session_duration = var.max_session_duration

  depends_on = [module.oidc_provider]
}

module "role_policy" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-iam-role-policy-aws.git?ref=b0613be694daf7898f1b7a446cd1cf9808c24eab"

  context   = module.this.context
  role_name = module.role.role_name
  policy    = var.inline_policy_json

  depends_on = [module.role]
}

data "aws_iam_policy_document" "github_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [module.oidc_provider.oidc_provider_arn]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = var.github_subjects
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = var.client_id_list
    }
  }
}
