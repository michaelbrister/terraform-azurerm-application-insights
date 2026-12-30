module "availability" {
  source                  = "git::https://github.com/michaelbrister/terraform-azurerm-application-insights-standard-web-test.git?ref=v0.1.0"
  for_each                = var.availability_tests
  workload                = "${var.workload}-${each.key}"
  environment             = var.environment
  location_short          = var.location_short
  instance                = var.instance
  resource_group_name     = var.resource_group_name
  location                = var.location
  tags                    = var.tags
  enable_default_tags     = var.enable_default_tags
  application_insights_id = azurerm_application_insights.this.id
  url                     = each.value.url
  enabled                 = each.value.enabled
  geo_locations           = each.value.geo_locations
  frequency               = each.value.frequency
  timeout                 = each.value.timeout
  expected_status_code    = each.value.expected_status_code
  content_match           = each.value.content_match
  certificate_days        = each.value.certificate_days
  alert = !var.monitoring.enabled || each.value.alert == null ? null : merge(each.value.alert, {
    action_group_ids = each.value.alert.action_group_ids == null ? var.monitoring.action_group_ids : each.value.alert.action_group_ids
  })
}
