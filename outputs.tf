output "id" {
  description = "Application Insights id."
  value       = azurerm_application_insights.this.id
}

output "name" {
  description = "Application Insights name."
  value       = azurerm_application_insights.this.name
}

output "app_id" {
  description = "Application Insights app id."
  value       = azurerm_application_insights.this.app_id
}

output "connection_string" {
  description = "Application Insights connection string."
  value       = azurerm_application_insights.this.connection_string
  sensitive   = true
}

output "instrumentation_key" {
  description = "Application Insights instrumentation key."
  value       = azurerm_application_insights.this.instrumentation_key
  sensitive   = true
}

output "monitor_metric_alert_ids" {
  description = "Monitor metric alert ids."
  value       = { for name, rule in module.monitor_metric_alert : name => rule.id }
}

output "diagnostic_setting_id" {
  description = "Diagnostic setting id."
  value       = one(module.diagnostics[*].id)
}

output "activity_alert_ids" {
  description = "Activity alert ids."
  value       = { for key, rule in module.activity_alert : key => rule.id }
}

output "availability_test_ids" {
  description = "Availability test ids."
  value       = { for k, v in module.availability : k => v.id }
}
output "availability_alert_ids" {
  description = "Availability alert ids."
  value       = { for k, v in module.availability : k => v.alert_id }
}
