provider "azurerm" {
  features {}
}
module "insights" {
  source              = "../.."
  workload            = "orders"
  environment         = "dev"
  location            = "eastus"
  resource_group_name = "rg-orders"
  workspace_id        = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.OperationalInsights/workspaces/law-orders"
}
