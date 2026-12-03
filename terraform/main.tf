resource "azurerm_resource_group" "lab" {
  name     = var.resource_group_name
  location = var.location

  tags = var.tags
}

resource "azurerm_virtual_network" "lab" {
  name                = var.vnet_name
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  address_space       = var.vnet_address_space

  tags = var.tags
}

resource "azurerm_subnet" "management" {
  name                            = "snet-management"
  resource_group_name             = azurerm_resource_group.lab.name
  virtual_network_name            = azurerm_virtual_network.lab.name
  address_prefixes                = [var.management_subnet_prefix]
  default_outbound_access_enabled = false
}

resource "azurerm_subnet" "workload" {
  name                            = "snet-workload"
  resource_group_name             = azurerm_resource_group.lab.name
  virtual_network_name            = azurerm_virtual_network.lab.name
  address_prefixes                = [var.workload_subnet_prefix]
  default_outbound_access_enabled = false
}

resource "azurerm_network_security_group" "management" {
  name                = "nsg-management"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name

  security_rule {
    name                       = "Allow-SSH-MyIP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.management_source_ip
    destination_address_prefix = "*"
  }

  tags = var.tags
}

resource "azurerm_network_security_group" "workload" {
  name                = "nsg-workload"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name

  tags = var.tags
}

resource "azurerm_subnet_network_security_group_association" "management" {
  subnet_id                 = azurerm_subnet.management.id
  network_security_group_id = azurerm_network_security_group.management.id
}

resource "azurerm_subnet_network_security_group_association" "workload" {
  subnet_id                 = azurerm_subnet.workload.id
  network_security_group_id = azurerm_network_security_group.workload.id
}

resource "azurerm_storage_account" "lab" {
  name                     = "stazureopslab26"
  resource_group_name      = azurerm_resource_group.lab.name
  location                 = azurerm_resource_group.lab.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"
  access_tier              = "Hot"

  https_traffic_only_enabled        = true
  min_tls_version                   = "TLS1_2"
  public_network_access             = "Enabled"
  shared_access_key_enabled         = true
  allow_nested_items_to_be_public   = false
  default_to_oauth_authentication   = true
  cross_tenant_replication_enabled  = false
  infrastructure_encryption_enabled = false

  blob_properties {
    versioning_enabled = false

    delete_retention_policy {
      days                     = 7
      permanent_delete_enabled = false
    }

    container_delete_retention_policy {
      days = 7
    }
  }

  tags = var.tags
}

resource "azurerm_storage_account_network_rules" "lab" {
  storage_account_id = azurerm_storage_account.lab.id

  default_action = "Deny"
  bypass         = ["AzureServices"]

  ip_rules = [
    var.storage_allowed_ip
  ]

  virtual_network_subnet_ids = [
    azurerm_subnet.management.id
  ]
}

resource "azurerm_role_assignment" "azure_ops_readers" {
  scope                = azurerm_resource_group.lab.id
  role_definition_name = "Reader"
  principal_id         = var.azure_ops_readers_group_id
}

resource "azurerm_resource_group_policy_assignment" "require_environment_tag" {
  name                 = "ab58b3f2dc4d5698b4bdf4c1"
  display_name         = "Require Environment tag - Azure Ops Lab"
  resource_group_id    = azurerm_resource_group.lab.id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/871b6d14-10aa-478d-b590-94f262ecfa99"

  parameters = jsonencode({
    tagName = {
      value = "Environment"
    }
  })

  non_compliance_message {
    content = "Resources in rg-azure-ops-lab must include the Environment tag."
  }
}

resource "azurerm_monitor_action_group" "azure_ops_email" {
  name                = "ag-azure-ops-email"
  resource_group_name = azurerm_resource_group.lab.name
  short_name          = "AzureOps"
  enabled             = true

  email_receiver {
    name                    = "nsg-policy-test_-EmailAction-"
    email_address           = "tristian6627@yahoo.co.uk"
    use_common_alert_schema = false
  }

  tags = var.tags
}

resource "azurerm_monitor_activity_log_alert" "admin_failures" {
  name                = "alert-azure-ops-admin-failures"
  resource_group_name = azurerm_resource_group.lab.name
  location            = "global"

  scopes = [
    "/subscriptions/85a4a3f6-aa8f-41a3-bc32-ba4dc371ada5/resourcegroups/rg-azure-ops-lab"
  ]

  description = "Notify when an administrative operation fails in the Azure operations lab."
  enabled     = true

  criteria {
    category = "Administrative"
    statuses = ["failed"]
  }

  action {
    action_group_id = "/subscriptions/85a4a3f6-aa8f-41a3-bc32-ba4dc371ada5/resourcegroups/rg-azure-ops-lab/providers/microsoft.insights/actiongroups/ag-azure-ops-email"
  }

  tags = var.tags
}

resource "azurerm_log_analytics_workspace" "lab" {
  name                = "law-azure-ops-lab"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags = var.tags
}

resource "azurerm_monitor_diagnostic_setting" "storage_blob" {
  name = "diag-storage-blob-to-law"

  target_resource_id = "${azurerm_storage_account.lab.id}/blobServices/default"

  log_analytics_workspace_id = azurerm_log_analytics_workspace.lab.id

  enabled_log {
    category = "StorageRead"
  }

  enabled_log {
    category = "StorageWrite"
  }

  enabled_log {
    category = "StorageDelete"
  }

  enabled_metric {
    category = "Transaction"
  }
}