variable "oidc_url" {
  description = "URL of the OIDC provider (default: GitHub Actions)"
  type        = string
  default     = "https://token.actions.githubusercontent.com"
}

variable "client_id_list" {
  description = "List of client IDs (audiences) for the OIDC provider"
  type        = list(string)
  default     = ["sts.amazonaws.com"]
}

variable "thumbprint_list" {
  description = "Server certificate thumbprints for the OIDC provider"
  type        = list(string)
  default     = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
}

variable "github_subjects" {
  description = "GitHub subject claims allowed to assume the role (e.g., repo:org/repo:ref:refs/heads/main)"
  type        = list(string)
  validation {
    condition     = length(var.github_subjects) > 0
    error_message = "github_subjects must contain at least one subject claim."
  }
}

variable "role_description" {
  description = "Description for the IAM role"
  type        = string
  default     = "Role for GitHub Actions OIDC"
}

variable "max_session_duration" {
  description = "Maximum session duration in seconds"
  type        = number
  default     = 3600
}

variable "inline_policy_json" {
  description = "JSON-encoded IAM policy document for the role's inline policy"
  type        = string
  validation {
    condition     = can(jsondecode(var.inline_policy_json))
    error_message = "inline_policy_json must be valid JSON."
  }
}
