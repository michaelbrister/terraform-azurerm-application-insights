variables {
  workload            = "orders"
  environment         = "dev"
  location            = "eastus"
  resource_group_name = "rg-orders"
  workspace_id        = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.OperationalInsights/workspaces/law-orders"
}
run "naming" {
  command = plan
  assert {
    condition     = local.name == "appi-orders-dev"
    error_message = "Check CAF naming."
  }
}
run "bad_sampling" {
  command = plan
  variables { sampling_percentage = 101 }
  expect_failures = [var.sampling_percentage]
}
run "bad_cap" {
  command = plan
  variables { daily_data_cap_in_gb = 0 }
  expect_failures = [var.daily_data_cap_in_gb]
}
