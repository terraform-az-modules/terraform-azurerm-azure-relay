mock_provider "azurerm" {
  mock_resource "azurerm_relay_namespace" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Relay/namespaces/relay-core-test-centralindia"
    }
  }
  mock_resource "azurerm_relay_hybrid_connection" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Relay/namespaces/relay-core-test-centralindia/hybridConnections/hc-test"
    }
  }
}

variables {
  name                = "core"
  environment         = "test"
  location            = "centralindia"
  resource_group_name = "rg-test"
}

# Every optional input left at its default.
run "defaults" {
  command = plan

  assert {
    condition     = length(azurerm_relay_namespace.main) == 1
    error_message = "The module should create one Relay namespace by default."
  }

  assert {
    condition     = azurerm_relay_namespace.main[0].sku_name == "Standard"
    error_message = "Default SKU should be Standard."
  }

  assert {
    condition     = startswith(azurerm_relay_namespace.main[0].name, "relay-")
    error_message = "With resource_position_prefix = true the name should start with relay-."
  }

  assert {
    condition     = length(azurerm_relay_hybrid_connection.main) == 0 && length(azurerm_relay_namespace_authorization_rule.main) == 0
    error_message = "No hybrid connection or SAS rule should be created by default."
  }

  assert {
    condition     = length(azurerm_private_endpoint.pep) == 0 && length(azurerm_monitor_diagnostic_setting.diag) == 0
    error_message = "Private endpoint and diagnostic setting should be off by default."
  }
}

# Diagnostic setting with metrics, the reason for the 4.31.0 floor (enabled_metric).
run "diagnostic_setting" {
  command = plan

  variables {
    enable_diagnostic          = true
    log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.OperationalInsights/workspaces/log-test"
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.diag) == 1
    error_message = "enable_diagnostic = true should create one diagnostic setting."
  }

  assert {
    condition     = [for m in azurerm_monitor_diagnostic_setting.diag[0].enabled_metric : m.category] == ["AllMetrics"]
    error_message = "metric_enabled = true (default) should send AllMetrics."
  }

  assert {
    condition     = [for l in azurerm_monitor_diagnostic_setting.diag[0].enabled_log : l.category_group] == ["allLogs"]
    error_message = "Default logs should send the allLogs category group."
  }
}

run "diagnostic_setting_without_metrics" {
  command = plan

  variables {
    enable_diagnostic  = true
    metric_enabled     = false
    storage_account_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Storage/storageAccounts/sttest"
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.diag[0].enabled_metric) == 0
    error_message = "metric_enabled = false should send no metrics."
  }
}

run "diagnostic_setting_needs_destination" {
  command = plan

  variables {
    enable_diagnostic = true
  }

  expect_failures = [azurerm_monitor_diagnostic_setting.diag]
}

run "hybrid_connections" {
  command = plan

  variables {
    authorization_rules = {
      listener = { listen = true }
    }
    hybrid_connections = {
      onprem = {
        user_metadata = "test"
        authorization_rules = {
          sender = { send = true }
        }
      }
      named = {
        name                          = "hc-custom"
        requires_client_authorization = false
      }
    }
  }

  assert {
    condition     = azurerm_relay_hybrid_connection.main["onprem"].name == "onprem" && azurerm_relay_hybrid_connection.main["named"].name == "hc-custom"
    error_message = "Hybrid connection name should default to the map key and accept an override."
  }

  assert {
    condition     = azurerm_relay_hybrid_connection.main["onprem"].requires_client_authorization == true && azurerm_relay_hybrid_connection.main["named"].requires_client_authorization == false
    error_message = "requires_client_authorization should default to true."
  }

  assert {
    condition     = azurerm_relay_namespace_authorization_rule.main["listener"].listen == true && azurerm_relay_namespace_authorization_rule.main["listener"].send == false && azurerm_relay_namespace_authorization_rule.main["listener"].manage == false
    error_message = "Namespace SAS rule should grant only what is set."
  }

  assert {
    condition     = keys(azurerm_relay_hybrid_connection_authorization_rule.main) == ["onprem/sender"]
    error_message = "Hybrid connection SAS rules should be keyed <connection>/<rule>."
  }

  assert {
    condition     = azurerm_relay_hybrid_connection_authorization_rule.main["onprem/sender"].send == true && azurerm_relay_hybrid_connection_authorization_rule.main["onprem/sender"].listen == false
    error_message = "Hybrid connection SAS rule should grant only send."
  }
}

run "manage_rule_needs_listen_and_send" {
  command = plan

  variables {
    authorization_rules = {
      admin = { manage = true }
    }
  }

  expect_failures = [var.authorization_rules]
}

run "private_endpoint" {
  command = plan

  variables {
    enable_private_endpoint    = true
    private_endpoint_subnet_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/virtualNetworks/vnet-test/subnets/snet-pe"
    private_dns_zone_ids       = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/privateDnsZones/privatelink.servicebus.windows.net"
  }

  assert {
    condition     = length(azurerm_private_endpoint.pep) == 1
    error_message = "enable_private_endpoint = true should create one private endpoint."
  }

  assert {
    condition     = azurerm_private_endpoint.pep[0].private_service_connection[0].subresource_names == tolist(["namespace"])
    error_message = "The private endpoint should target the namespace subresource."
  }

  assert {
    condition     = azurerm_private_endpoint.pep[0].location == "centralindia"
    error_message = "The private endpoint should default to the namespace location."
  }
}

run "disabled" {
  command = plan

  variables {
    enable                  = false
    enable_diagnostic       = true
    enable_private_endpoint = true
    hybrid_connections      = { onprem = {} }
  }

  assert {
    condition     = length(azurerm_relay_namespace.main) == 0 && length(azurerm_relay_hybrid_connection.main) == 0
    error_message = "enable = false should create no namespace or hybrid connection."
  }

  assert {
    condition     = length(azurerm_private_endpoint.pep) == 0 && length(azurerm_monitor_diagnostic_setting.diag) == 0
    error_message = "enable = false should create no private endpoint or diagnostic setting."
  }

  assert {
    condition     = output.id == null && output.name == null
    error_message = "Outputs should be null when the module is disabled."
  }
}
