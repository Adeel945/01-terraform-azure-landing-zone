variable "subscription_id" {
  description = "The Azure subscription ID used for deployment."
  type        = string
  sensitive   = true
}

variable "location" {
  description = "The Azure region for the deployment."
  type        = string
  default     = "uksouth"
}

variable "environment" {
  description = "The deployment environment."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "Environment must be dev, test or prod."
  }
}

variable "project_name" {
  description = "The short project name used in Azure resource names."
  type        = string
  default     = "portfolio"
}

variable "tenant_id" {
  description = "Azure tenant ID."
  type        = string
}

variable "alert_email" {
  description = "Email address used for Azure Monitor notifications."
  type        = string
  sensitive   = true
}