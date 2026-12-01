import {
  to = azurerm_resource_group.lab
  id = "/subscriptions/85a4a3f6-aa8f-41a3-bc32-ba4dc371ada5/resourceGroups/rg-azure-ops-lab"
}

import {
  to = azurerm_virtual_network.lab
  id = "/subscriptions/85a4a3f6-aa8f-41a3-bc32-ba4dc371ada5/resourceGroups/rg-azure-ops-lab/providers/Microsoft.Network/virtualNetworks/vnet-azure-ops-lab"
}

import {
  to = azurerm_subnet.management
  id = "/subscriptions/85a4a3f6-aa8f-41a3-bc32-ba4dc371ada5/resourceGroups/rg-azure-ops-lab/providers/Microsoft.Network/virtualNetworks/vnet-azure-ops-lab/subnets/snet-management"
}

import {
  to = azurerm_subnet.workload
  id = "/subscriptions/85a4a3f6-aa8f-41a3-bc32-ba4dc371ada5/resourceGroups/rg-azure-ops-lab/providers/Microsoft.Network/virtualNetworks/vnet-azure-ops-lab/subnets/snet-workload"
}

import {
  to = azurerm_network_security_group.management
  id = "/subscriptions/85a4a3f6-aa8f-41a3-bc32-ba4dc371ada5/resourceGroups/rg-azure-ops-lab/providers/Microsoft.Network/networkSecurityGroups/nsg-management"
}

import {
  to = azurerm_network_security_group.workload
  id = "/subscriptions/85a4a3f6-aa8f-41a3-bc32-ba4dc371ada5/resourceGroups/rg-azure-ops-lab/providers/Microsoft.Network/networkSecurityGroups/nsg-workload"
}

import {
  to = azurerm_subnet_network_security_group_association.management
  id = "/subscriptions/85a4a3f6-aa8f-41a3-bc32-ba4dc371ada5/resourceGroups/rg-azure-ops-lab/providers/Microsoft.Network/virtualNetworks/vnet-azure-ops-lab/subnets/snet-management"
}

import {
  to = azurerm_subnet_network_security_group_association.workload
  id = "/subscriptions/85a4a3f6-aa8f-41a3-bc32-ba4dc371ada5/resourceGroups/rg-azure-ops-lab/providers/Microsoft.Network/virtualNetworks/vnet-azure-ops-lab/subnets/snet-workload"
}

import {
  to = azurerm_storage_account.lab
  id = "/subscriptions/85a4a3f6-aa8f-41a3-bc32-ba4dc371ada5/resourceGroups/rg-azure-ops-lab/providers/Microsoft.Storage/storageAccounts/stazureopslab26"
}

import {
  to = azurerm_storage_account_network_rules.lab
  id = "/subscriptions/85a4a3f6-aa8f-41a3-bc32-ba4dc371ada5/resourceGroups/rg-azure-ops-lab/providers/Microsoft.Storage/storageAccounts/stazureopslab26"
}

import {
  to = azurerm_role_assignment.azure_ops_readers
  id = "/subscriptions/85a4a3f6-aa8f-41a3-bc32-ba4dc371ada5/resourceGroups/rg-azure-ops-lab/providers/Microsoft.Authorization/roleAssignments/8ed30933-4464-412c-a0eb-a382a132fb38"
}

import {
  to = azurerm_resource_group_policy_assignment.require_environment_tag
  id = "/subscriptions/85a4a3f6-aa8f-41a3-bc32-ba4dc371ada5/resourceGroups/rg-azure-ops-lab/providers/Microsoft.Authorization/policyAssignments/ab58b3f2dc4d5698b4bdf4c1"
}

import {
  to = azurerm_monitor_action_group.azure_ops_email
  id = "/subscriptions/85a4a3f6-aa8f-41a3-bc32-ba4dc371ada5/resourceGroups/rg-azure-ops-lab/providers/Microsoft.Insights/actionGroups/ag-azure-ops-email"
}

import {
  to = azurerm_monitor_activity_log_alert.admin_failures
  id = "/subscriptions/85a4a3f6-aa8f-41a3-bc32-ba4dc371ada5/resourceGroups/rg-azure-ops-lab/providers/Microsoft.Insights/activityLogAlerts/alert-azure-ops-admin-failures"
}