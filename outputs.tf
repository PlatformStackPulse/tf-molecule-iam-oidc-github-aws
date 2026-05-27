output "enabled" {
  description = "Whether the module is enabled"
  value       = local.enabled
}

output "oidc_provider_arn" {
  description = "ARN of the OIDC provider"
  value       = module.oidc_provider.oidc_provider_arn
}

output "role_arn" {
  description = "ARN of the IAM role"
  value       = module.role.role_arn
}

output "role_name" {
  description = "Name of the IAM role"
  value       = module.role.role_name
}
