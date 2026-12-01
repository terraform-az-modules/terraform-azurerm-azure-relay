##-----------------------------------------------------------------------------
# Standard Tagging Module – Applies standard tags to all resources for traceability
##-----------------------------------------------------------------------------
module "labels" {
  source          = "terraform-az-modules/tags/azurerm"
  version         = "1.0.2"
  name            = var.custom_name == null ? var.name : var.custom_name
  location        = var.location
  environment     = var.environment
  managedby       = var.managedby
  label_order     = var.label_order
  repository      = var.repository
  deployment_mode = var.deployment_mode
  extra_tags      = var.extra_tags
}

##-----------------------------------------------------------------------------
## Azure Relay Namespace
##-----------------------------------------------------------------------------
resource "azurerm_relay_namespace" "main" {
  count               = var.enable ? 1 : 0
  name                = var.resource_position_prefix ? format("relay-%s", local.name) : format("%s-relay", local.name)
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = var.sku_name
  tags                = module.labels.tags

  dynamic "timeouts" {
    for_each = var.timeouts != null ? [var.timeouts] : []
    content {
      create = timeouts.value.create
      read   = timeouts.value.read
      update = timeouts.value.update
      delete = timeouts.value.delete
    }
  }
}

##-----------------------------------------------------------------------------
## Hybrid Connections
##-----------------------------------------------------------------------------
resource "azurerm_relay_hybrid_connection" "main" {
  for_each                      = var.enable ? var.hybrid_connections : {}
  name                          = coalesce(each.value.name, each.key)
  resource_group_name           = var.resource_group_name
  relay_namespace_name          = azurerm_relay_namespace.main[0].name
  requires_client_authorization = each.value.requires_client_authorization
  user_metadata                 = each.value.user_metadata
}

##-----------------------------------------------------------------------------
## Private Endpoint - Private network access to the Relay Namespace
## Subresource: namespace  |  Private DNS: privatelink.servicebus.windows.net
##-----------------------------------------------------------------------------
resource "azurerm_private_endpoint" "pep" {
  count               = var.enable && var.enable_private_endpoint ? 1 : 0
  name                = var.resource_position_prefix ? format("pe-%s", azurerm_relay_namespace.main[0].name) : format("%s-pe", azurerm_relay_namespace.main[0].name)
  location            = var.private_endpoint_location == null ? var.location : var.private_endpoint_location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id
  tags                = module.labels.tags

  lifecycle {
    precondition {
      condition     = var.private_endpoint_subnet_id != null && trimspace(var.private_endpoint_subnet_id) != ""
      error_message = "private_endpoint_subnet_id must be set when enable_private_endpoint is true."
    }

    precondition {
      condition     = var.private_dns_zone_ids != null && trimspace(var.private_dns_zone_ids) != ""
      error_message = "private_dns_zone_ids must be set when enable_private_endpoint is true."
    }
  }

  private_dns_zone_group {
    name                 = var.resource_position_prefix ? format("dns-zone-group-%s", azurerm_relay_namespace.main[0].name) : format("%s-dns-zone-group", azurerm_relay_namespace.main[0].name)
    private_dns_zone_ids = [var.private_dns_zone_ids]
  }

  private_service_connection {
    name                           = var.resource_position_prefix ? format("psc-%s", azurerm_relay_namespace.main[0].name) : format("%s-psc", azurerm_relay_namespace.main[0].name)
    is_manual_connection           = false
    private_connection_resource_id = azurerm_relay_namespace.main[0].id
    subresource_names              = ["namespace"]
  }
}

##-----------------------------------------------------------------------------
## Diagnostic Setting - Monitoring and logging for Relay Namespace
##-----------------------------------------------------------------------------
resource "azurerm_monitor_diagnostic_setting" "diag" {
  count                      = var.enable && var.enable_diagnostic ? 1 : 0
  name                       = var.resource_position_prefix ? format("diag-log-%s", azurerm_relay_namespace.main[0].name) : format("%s-diag-log", azurerm_relay_namespace.main[0].name)
  target_resource_id         = azurerm_relay_namespace.main[0].id
  storage_account_id         = var.storage_account_id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  lifecycle {
    precondition {
      condition = anytrue([
        var.log_analytics_workspace_id != null && trimspace(var.log_analytics_workspace_id) != "",
        var.storage_account_id != null && trimspace(var.storage_account_id) != "",
      ])
      error_message = "Set log_analytics_workspace_id or storage_account_id when enable_diagnostic is true."
    }
  }

  dynamic "enabled_log" {
    for_each = var.logs
    content {
      category_group = lookup(enabled_log.value, "category_group", null)
      category       = lookup(enabled_log.value, "category", null)
    }
  }

  dynamic "enabled_metric" {
    for_each = var.metric_enabled ? ["AllMetrics"] : []
    content {
      category = enabled_metric.value
    }
  }
}
