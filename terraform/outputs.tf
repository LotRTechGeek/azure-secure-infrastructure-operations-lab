output "resource_group_name" {
  description = "Name of the Azure lab resource group."
  value       = azurerm_resource_group.lab.name
}

output "virtual_network_name" {
  description = "Name of the Azure lab virtual network."
  value       = azurerm_virtual_network.lab.name
}

output "management_subnet_id" {
  description = "Resource ID of the management subnet."
  value       = azurerm_subnet.management.id
}

output "workload_subnet_id" {
  description = "Resource ID of the workload subnet."
  value       = azurerm_subnet.workload.id
}