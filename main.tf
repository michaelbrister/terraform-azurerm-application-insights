resource "azurerm_application_insights" "this" {
  name                         = local.name
  tags                         = local.tags
  location                     = var.location
  resource_group_name          = var.resource_group_name
  workspace_id                 = var.workspace_id
  application_type             = var.application_type
  sampling_percentage          = var.sampling_percentage
  retention_in_days            = var.retention_in_days
  daily_data_cap_in_gb         = var.daily_data_cap_in_gb
  local_authentication_enabled = var.local_authentication_enabled
  internet_ingestion_enabled   = var.internet_ingestion_enabled
  internet_query_enabled       = var.internet_query_enabled
}
