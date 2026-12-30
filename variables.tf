variable "workload" {
  description = "Short workload or application name used in CAF naming (appi-<workload>-<environment>[-<location_short>][-<instance>])."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$", lower(var.workload))) && !strcontains(var.workload, "--")
    error_message = "workload must contain only alphanumeric characters and single hyphens, and cannot start or end with a hyphen."
  }
}

variable "environment" {
  description = "Environment identifier used in CAF naming and default tags (e.g., dev, test, stg, prod)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$", lower(var.environment))) && !strcontains(var.environment, "--")
    error_message = "environment must contain only alphanumeric characters and single hyphens, and cannot start or end with a hyphen."
  }
}

variable "location_short" {
  description = "Optional short Azure region code for CAF naming (e.g., eus, eus2, wus2, weu, neu, uks, cac). Omit to keep names shorter."
  type        = string
  default     = null

  validation {
    condition     = var.location_short == null ? true : can(regex("^[a-z0-9]{2,8}$", lower(var.location_short)))
    error_message = "location_short must be 2 to 8 alphanumeric characters (e.g., eus, eus2, weu)."
  }
}

variable "instance" {
  description = "Optional instance suffix for CAF naming when deploying multiple instances (e.g., 001, 01)."
  type        = string
  default     = null

  validation {
    condition     = var.instance == null ? true : can(regex("^[a-z0-9]{1,6}$", lower(var.instance)))
    error_message = "instance must be 1 to 6 alphanumeric characters (e.g., 001)."
  }
}

variable "name_override" {
  description = "Explicit component name. Retain the appi- prefix."
  type        = string
  default     = null
  validation {
    condition     = length(var.name_override == null ? local.generated_name : var.name_override) <= 60 && can(regex("^appi-[a-z0-9]+(-[a-z0-9]+)*$", var.name_override == null ? local.generated_name : lower(var.name_override)))
    error_message = "Use an appi- name of at most 60 characters with alphanumeric segments and single hyphens."
  }
}

variable "resource_group_name" {
  description = "Existing resource group that owns the component."
  type        = string
  nullable    = false
}

variable "location" {
  description = "Azure region for the component."
  type        = string
  nullable    = false
}

variable "enable_default_tags" {
  description = "When true, merges default CAF-aligned tags (Environment, Workload, ManagedBy) with var.tags."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Map of resource tags to apply to the resources. Overrides default tags on matching keys."
  type        = map(string)
  default     = {}
}

variable "monitoring" {
  description = "Optional metric rules scoped to this resource. Per-rule action groups override the shared list."
  type = object({
    activity_alerts = optional(map(object({
      enabled          = optional(bool, true)
      operation_name   = string
      status           = optional(string)
      action_group_ids = optional(list(string))
    })), {})
    diagnostics      = optional(object({ workspace_id = string }))
    enabled          = optional(bool, true)
    instance         = optional(string)
    action_group_ids = optional(list(string), [])
    alerts = optional(map(object({
      metric_name    = string
      aggregation    = optional(string, "Average")
      operator       = optional(string, "GreaterThanOrEqual")
      threshold      = optional(number)
      severity_alias = optional(string)
      dynamic_threshold = optional(object({
        alert_sensitivity        = optional(string, "Medium")
        evaluation_total_count   = optional(number, 4)
        evaluation_failure_count = optional(number, 4)
        ignore_data_before       = optional(string)
      }))
      severity           = optional(number, 2)
      enabled            = optional(bool, true)
      description        = optional(string)
      frequency          = optional(string, "PT1M")
      window_size        = optional(string, "PT5M")
      runbook_url        = optional(string)
      webhook_properties = optional(map(string), {})
      dimensions         = optional(map(object({ operator = optional(string, "Include"), values = list(string) })), {})
      action_group_ids   = optional(list(string))
    })), {})
  })
  default  = {}
  nullable = false
  validation {
    condition     = alltrue([for alert in values(var.monitoring.alerts) : (alert.threshold == null) != (alert.dynamic_threshold == null)])
    error_message = "Each alert requires either threshold or dynamic_threshold."
  }
}

variable "workspace_id" {
  description = "Log Analytics workspace resource ID."
  type        = string
  nullable    = false
  validation {
    condition     = can(regex("(?i)^/subscriptions/[^/]+/resourceGroups/[^/]+/providers/Microsoft[.]OperationalInsights/workspaces/[^/]+$", var.workspace_id))
    error_message = "Invalid workspace_id. Log Analytics workspace resource ID."
  }
}

variable "application_type" {
  description = "Application workload type."
  type        = string
  default     = "web"
  nullable    = false
}

variable "sampling_percentage" {
  description = "Percentage of telemetry retained."
  type        = number
  default     = 100
  nullable    = false
  validation {
    condition     = var.sampling_percentage > 0 && var.sampling_percentage <= 100
    error_message = "Invalid sampling_percentage. Percentage of telemetry retained."
  }
}

variable "retention_in_days" {
  description = "Component retention in days. Configure workspace table retention separately."
  type        = number
  default     = 90
  nullable    = false
  validation {
    condition     = contains([30, 60, 90, 120, 180, 270, 365, 550, 730], var.retention_in_days)
    error_message = "Invalid retention_in_days. Component retention in days. Configure workspace table retention separately."
  }
}

variable "daily_data_cap_in_gb" {
  description = "Optional daily telemetry cap in GB."
  type        = number
  default     = null
  validation {
    condition     = var.daily_data_cap_in_gb == null ? true : var.daily_data_cap_in_gb > 0
    error_message = "Invalid daily_data_cap_in_gb. Optional daily telemetry cap in GB."
  }
}

variable "local_authentication_enabled" {
  description = "Allow connection-string authentication. Disable for Entra-only clients."
  type        = bool
  default     = true
  nullable    = false
}

variable "internet_ingestion_enabled" {
  description = "Allow ingestion over public endpoints."
  type        = bool
  default     = true
  nullable    = false
}

variable "internet_query_enabled" {
  description = "Allow queries over public endpoints."
  type        = bool
  default     = true
  nullable    = false
}


variable "availability_tests" {
  description = "Public HTTPS probes keyed by a short lowercase name. Empty by default."
  type = map(object({
    url                  = string
    enabled              = optional(bool, true)
    geo_locations        = optional(set(string))
    frequency            = optional(number)
    timeout              = optional(number)
    expected_status_code = optional(number)
    content_match        = optional(string)
    certificate_days     = optional(number)
    alert                = optional(object({ failed_location_count = number, action_group_ids = optional(list(string)), severity = optional(number, 2) }))
  }))
  default  = {}
  nullable = false
  validation {
    condition     = alltrue([for key in keys(var.availability_tests) : can(regex("^[a-z0-9]+(-[a-z0-9]+)*$", key))])
    error_message = "Use lowercase alphanumeric words separated by single hyphens."
  }
}
