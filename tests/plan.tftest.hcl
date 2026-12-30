mock_provider "azurerm" {}
variables {
  workload            = "orders"
  environment         = "dev"
  location            = "eastus"
  resource_group_name = "rg-orders"
  workspace_id        = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.OperationalInsights/workspaces/law-orders"
}
run "defaults" {
  command = plan
  assert {
    condition     = azurerm_application_insights.this.workspace_id == var.workspace_id && length(output.monitor_metric_alert_ids) == 0
    error_message = "Check workspace and monitoring."
  }
}
run "sampling_and_alerts" {
  command = plan
  variables {
    sampling_percentage  = 50
    daily_data_cap_in_gb = 2
    monitoring = {
      alerts = { failures = { metric_name = "requests/failed", aggregation = "Total", threshold = 5 } }
    }
  }
  assert {
    condition     = azurerm_application_insights.this.sampling_percentage == 50 && contains(keys(output.monitor_metric_alert_ids), "failures")
    error_message = "Expected sampling and failure alert."
  }
}

run "public_probe" {
  command = plan
  variables {
    availability_tests = { health = { url = "https://example.com/", alert = { failed_location_count = 2 } } }
  }
  assert {
    condition     = contains(keys(output.availability_test_ids), "health")
    error_message = "Expected an optional availability test."
  }
}
