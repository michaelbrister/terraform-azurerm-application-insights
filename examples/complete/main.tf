provider "azurerm" {
  features {}
}
module "insights" {
  source               = "../.."
  workload             = "orders"
  environment          = "dev"
  location             = "eastus"
  resource_group_name  = "rg-orders"
  workspace_id         = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.OperationalInsights/workspaces/law-orders"
  sampling_percentage  = 50
  daily_data_cap_in_gb = 2
  availability_tests   = { health = { url = "https://example.com/", alert = { failed_location_count = 2 } } }
  monitoring = {
    alerts = { failures = { metric_name = "requests/failed", aggregation = "Total", threshold = 5 } }
  }
}
