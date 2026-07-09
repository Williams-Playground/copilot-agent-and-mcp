# generated-by-copilot: Input variable definitions for the bookfavorites platform.
# Sensitive variables (jwt_secret) must be supplied at runtime — never commit
# real values to source control.

variable "app_name" {
  type        = string
  default     = "bookfavorites"
  description = <<-DESC
    Short application name used in every resource name.
    Keep it lowercase, alphanumeric + hyphens only (max 16 chars) so that
    the derived names stay within Azure limits (e.g. Key Vault ≤ 24 chars).
  DESC

  validation {
    condition     = can(regex("^[a-z0-9-]{1,16}$", var.app_name))
    error_message = "app_name must be 1-16 lowercase alphanumeric characters or hyphens."
  }
}

variable "environment" {
  type        = string
  default     = "prod"
  description = "Deployment environment label (e.g. prod, staging, dev)."

  validation {
    condition     = contains(["prod", "staging", "dev", "test"], var.environment)
    error_message = "environment must be one of: prod, staging, dev, test."
  }
}

variable "location" {
  type        = string
  default     = "eastus2"
  description = "Azure region for all resources."
}

variable "jwt_secret" {
  type        = string
  sensitive   = true
  description = <<-DESC
    JWT signing secret stored in Key Vault as the 'JWT-SECRET' secret.
    Must be supplied at apply time (e.g. via TF_VAR_jwt_secret env-var or
    an encrypted secrets manager). No default — never hardcode this value.
  DESC

  validation {
    condition     = length(var.jwt_secret) >= 32
    error_message = "jwt_secret must be at least 32 characters long."
  }
}
