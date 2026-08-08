variable "resource_group_name" {
  description = "Resource group containing monitoring resources."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "log_analytics_workspace_name" {
  description = "Log Analytics Workspace name."
  type        = string
}

variable "action_group_name" {
  description = "Azure Monitor Action Group name."
  type        = string
}

variable "action_group_short_name" {
  description = "Azure Monitor Action Group short name."
  type        = string
}

variable "subscription_id" {
  description = "Azure Subscription ID."
  type        = string
}

variable "alert_email" {
  description = "Email address used for Azure Monitor alerts."
  type        = string
}

variable "tags" {
  description = "Tags applied to resources."
  type        = map(string)
  default     = {}
}