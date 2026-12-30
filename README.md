# Workspace-based Azure Application Insights

See [basic](examples/basic) and [sampled telemetry with a failure alert](examples/complete). Supply an existing Log Analytics workspace ID. Use the sensitive connection_string output with an instrumented application. Protect Terraform state. Configure Entra authentication on the sending workload when disabling local authentication. The AzureRM component has no identity block.

Metric rules, administrative alerts and optional metric export use monitoring modules pinned to GitHub release v0.1.0. Configure retention for workspace tables on the workspace.

## Usage

Place the calling root beside this module, configure AzureRM there and replace the sample values.

```hcl
module "insights" {
  source              = "../terraform-azurerm-application-insights"
  workload            = "orders"
  environment         = "dev"
  location            = "eastus"
  resource_group_name = "rg-orders"
  workspace_id        = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.OperationalInsights/workspaces/law-orders"
}
```

## Public endpoint checks

Terraform downloads the Standard Web Test module from GitHub at v0.1.0. The complete example adds an HTTPS test. Tests run independently of monitoring.enabled, which gates alert creation. Alerts inherit monitoring.action_group_ids unless overridden. Leave availability_tests empty for private-only applications.

## Module checks

Run `make docs` after changing the interface. Run `make check` for formatting, validation, TFLint, mocked tests, documentation drift and a Trivy configuration scan. Run `make test-integration` for the provider-backed mock suite. See the CI workflow for tool versions.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 4.81 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | ~> 4.81 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_activity_alert"></a> [activity\_alert](#module\_activity\_alert) | git::https://github.com/michaelbrister/terraform-azurerm-monitor-activity-log-alert.git | v0.1.0 |
| <a name="module_availability"></a> [availability](#module\_availability) | git::https://github.com/michaelbrister/terraform-azurerm-application-insights-standard-web-test.git | v0.1.0 |
| <a name="module_diagnostics"></a> [diagnostics](#module\_diagnostics) | git::https://github.com/michaelbrister/terraform-azurerm-monitor-diagnostic-setting.git | v0.1.0 |
| <a name="module_monitor_metric_alert"></a> [monitor\_metric\_alert](#module\_monitor\_metric\_alert) | git::https://github.com/michaelbrister/terraform-azurerm-monitor-metric-alert.git | v0.1.0 |

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_application_insights.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/application_insights) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_application_type"></a> [application\_type](#input\_application\_type) | Application workload type. | `string` | `"web"` | no |
| <a name="input_availability_tests"></a> [availability\_tests](#input\_availability\_tests) | Public HTTPS probes keyed by a short lowercase name. Empty by default. | <pre>map(object({<br/>    url                  = string<br/>    enabled              = optional(bool, true)<br/>    geo_locations        = optional(set(string))<br/>    frequency            = optional(number)<br/>    timeout              = optional(number)<br/>    expected_status_code = optional(number)<br/>    content_match        = optional(string)<br/>    certificate_days     = optional(number)<br/>    alert                = optional(object({ failed_location_count = number, action_group_ids = optional(list(string)), severity = optional(number, 2) }))<br/>  }))</pre> | `{}` | no |
| <a name="input_daily_data_cap_in_gb"></a> [daily\_data\_cap\_in\_gb](#input\_daily\_data\_cap\_in\_gb) | Optional daily telemetry cap in GB. | `number` | `null` | no |
| <a name="input_enable_default_tags"></a> [enable\_default\_tags](#input\_enable\_default\_tags) | When true, merges default CAF-aligned tags (Environment, Workload, ManagedBy) with var.tags. | `bool` | `true` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment identifier used in CAF naming and default tags (e.g., dev, test, stg, prod). | `string` | n/a | yes |
| <a name="input_instance"></a> [instance](#input\_instance) | Optional instance suffix for CAF naming when deploying multiple instances (e.g., 001, 01). | `string` | `null` | no |
| <a name="input_internet_ingestion_enabled"></a> [internet\_ingestion\_enabled](#input\_internet\_ingestion\_enabled) | Allow ingestion over public endpoints. | `bool` | `true` | no |
| <a name="input_internet_query_enabled"></a> [internet\_query\_enabled](#input\_internet\_query\_enabled) | Allow queries over public endpoints. | `bool` | `true` | no |
| <a name="input_local_authentication_enabled"></a> [local\_authentication\_enabled](#input\_local\_authentication\_enabled) | Allow connection-string authentication. Disable for Entra-only clients. | `bool` | `true` | no |
| <a name="input_location"></a> [location](#input\_location) | Azure region for the component. | `string` | n/a | yes |
| <a name="input_location_short"></a> [location\_short](#input\_location\_short) | Optional short Azure region code for CAF naming (e.g., eus, eus2, wus2, weu, neu, uks, cac). Omit to keep names shorter. | `string` | `null` | no |
| <a name="input_monitoring"></a> [monitoring](#input\_monitoring) | Optional metric rules scoped to this resource. Per-rule action groups override the shared list. | <pre>object({<br/>    activity_alerts = optional(map(object({<br/>      enabled          = optional(bool, true)<br/>      operation_name   = string<br/>      status           = optional(string)<br/>      action_group_ids = optional(list(string))<br/>    })), {})<br/>    diagnostics      = optional(object({ workspace_id = string }))<br/>    enabled          = optional(bool, true)<br/>    instance         = optional(string)<br/>    action_group_ids = optional(list(string), [])<br/>    alerts = optional(map(object({<br/>      metric_name    = string<br/>      aggregation    = optional(string, "Average")<br/>      operator       = optional(string, "GreaterThanOrEqual")<br/>      threshold      = optional(number)<br/>      severity_alias = optional(string)<br/>      dynamic_threshold = optional(object({<br/>        alert_sensitivity        = optional(string, "Medium")<br/>        evaluation_total_count   = optional(number, 4)<br/>        evaluation_failure_count = optional(number, 4)<br/>        ignore_data_before       = optional(string)<br/>      }))<br/>      severity           = optional(number, 2)<br/>      enabled            = optional(bool, true)<br/>      description        = optional(string)<br/>      frequency          = optional(string, "PT1M")<br/>      window_size        = optional(string, "PT5M")<br/>      runbook_url        = optional(string)<br/>      webhook_properties = optional(map(string), {})<br/>      dimensions         = optional(map(object({ operator = optional(string, "Include"), values = list(string) })), {})<br/>      action_group_ids   = optional(list(string))<br/>    })), {})<br/>  })</pre> | `{}` | no |
| <a name="input_name_override"></a> [name\_override](#input\_name\_override) | Explicit component name. Retain the appi- prefix. | `string` | `null` | no |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Existing resource group that owns the component. | `string` | n/a | yes |
| <a name="input_retention_in_days"></a> [retention\_in\_days](#input\_retention\_in\_days) | Component retention in days. Configure workspace table retention separately. | `number` | `90` | no |
| <a name="input_sampling_percentage"></a> [sampling\_percentage](#input\_sampling\_percentage) | Percentage of telemetry retained. | `number` | `100` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Map of resource tags to apply to the resources. Overrides default tags on matching keys. | `map(string)` | `{}` | no |
| <a name="input_workload"></a> [workload](#input\_workload) | Short workload or application name used in CAF naming (appi-<workload>-<environment>[-<location\_short>][-<instance>]). | `string` | n/a | yes |
| <a name="input_workspace_id"></a> [workspace\_id](#input\_workspace\_id) | Log Analytics workspace resource ID. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_activity_alert_ids"></a> [activity\_alert\_ids](#output\_activity\_alert\_ids) | Activity alert ids. |
| <a name="output_app_id"></a> [app\_id](#output\_app\_id) | Application Insights app id. |
| <a name="output_availability_alert_ids"></a> [availability\_alert\_ids](#output\_availability\_alert\_ids) | Availability alert ids. |
| <a name="output_availability_test_ids"></a> [availability\_test\_ids](#output\_availability\_test\_ids) | Availability test ids. |
| <a name="output_connection_string"></a> [connection\_string](#output\_connection\_string) | Application Insights connection string. |
| <a name="output_diagnostic_setting_id"></a> [diagnostic\_setting\_id](#output\_diagnostic\_setting\_id) | Diagnostic setting id. |
| <a name="output_id"></a> [id](#output\_id) | Application Insights id. |
| <a name="output_instrumentation_key"></a> [instrumentation\_key](#output\_instrumentation\_key) | Application Insights instrumentation key. |
| <a name="output_monitor_metric_alert_ids"></a> [monitor\_metric\_alert\_ids](#output\_monitor\_metric\_alert\_ids) | Monitor metric alert ids. |
| <a name="output_name"></a> [name](#output\_name) | Application Insights name. |
<!-- END_TF_DOCS -->