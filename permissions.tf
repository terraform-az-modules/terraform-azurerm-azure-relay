##-----------------------------------------------------------------------------
## Permissions, Roles, and Policies
##-----------------------------------------------------------------------------

##-----------------------------------------------------------------------------
## Namespace Authorization Rules (SAS policies)
## Prefer least-privilege per-client rules over RootManageSharedAccessKey.
##-----------------------------------------------------------------------------
resource "azurerm_relay_namespace_authorization_rule" "main" {
  for_each            = var.enable ? var.authorization_rules : {}
  name                = coalesce(each.value.name, each.key)
  resource_group_name = var.resource_group_name
  namespace_name      = azurerm_relay_namespace.main[0].name
  listen              = each.value.listen
  send                = each.value.send
  manage              = each.value.manage
}

##-----------------------------------------------------------------------------
## Hybrid Connection Authorization Rules (SAS policies scoped to one connection)
##-----------------------------------------------------------------------------
resource "azurerm_relay_hybrid_connection_authorization_rule" "main" {
  for_each               = var.enable ? { for rule in local.hybrid_connection_authorization_rules : rule.key => rule } : {}
  name                   = each.value.rule_name
  resource_group_name    = var.resource_group_name
  namespace_name         = azurerm_relay_namespace.main[0].name
  hybrid_connection_name = azurerm_relay_hybrid_connection.main[each.value.hybrid_connection_key].name
  listen                 = each.value.listen
  send                   = each.value.send
  manage                 = each.value.manage
}

##-----------------------------------------------------------------------------
## Azure RBAC Role Assignments on the Relay Namespace
## Built-in roles: Azure Relay Owner | Azure Relay Listener | Azure Relay Sender
##-----------------------------------------------------------------------------
resource "azurerm_role_assignment" "relay" {
  for_each             = var.enable ? var.role_assignments : {}
  scope                = azurerm_relay_namespace.main[0].id
  role_definition_name = each.value.role_definition_name
  principal_id         = each.value.principal_id
}
