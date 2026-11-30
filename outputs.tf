##-----------------------------------------------------------------------------
## Azure Relay Namespace
##-----------------------------------------------------------------------------
output "id" {
  value       = try(azurerm_relay_namespace.main[0].id, null)
  description = "The ID of the Azure Relay Namespace"
}

output "name" {
  value       = try(azurerm_relay_namespace.main[0].name, null)
  description = "The name of the Azure Relay Namespace"
}

output "location" {
  value       = try(azurerm_relay_namespace.main[0].location, null)
  description = "The Azure Region of the Azure Relay Namespace"
}

output "resource_group_name" {
  value       = try(azurerm_relay_namespace.main[0].resource_group_name, null)
  description = "The Resource Group of the Azure Relay Namespace"
}

output "sku_name" {
  value       = try(azurerm_relay_namespace.main[0].sku_name, null)
  description = "The SKU name of the Azure Relay Namespace"
}

output "metric_id" {
  value       = try(azurerm_relay_namespace.main[0].metric_id, null)
  description = "The Identifier for Azure Insights metrics"
}

##-----------------------------------------------------------------------------
## Root Shared Access Keys (RootManageSharedAccessKey – created by Azure)
## Prefer custom authorization_rules over these for application use.
##-----------------------------------------------------------------------------
output "primary_connection_string" {
  value       = try(azurerm_relay_namespace.main[0].primary_connection_string, null)
  description = "The primary connection string for RootManageSharedAccessKey"
  sensitive   = true
}

output "secondary_connection_string" {
  value       = try(azurerm_relay_namespace.main[0].secondary_connection_string, null)
  description = "The secondary connection string for RootManageSharedAccessKey"
  sensitive   = true
}

output "primary_key" {
  value       = try(azurerm_relay_namespace.main[0].primary_key, null)
  description = "The primary access key for RootManageSharedAccessKey"
  sensitive   = true
}

output "secondary_key" {
  value       = try(azurerm_relay_namespace.main[0].secondary_key, null)
  description = "The secondary access key for RootManageSharedAccessKey"
  sensitive   = true
}

##-----------------------------------------------------------------------------
## Namespace Authorization Rules
##-----------------------------------------------------------------------------
output "authorization_rule_ids" {
  value       = { for k, v in azurerm_relay_namespace_authorization_rule.main : k => v.id }
  description = "Map of namespace authorization rule keys to their resource IDs"
}

output "authorization_rule_primary_keys" {
  value       = { for k, v in azurerm_relay_namespace_authorization_rule.main : k => v.primary_key }
  description = "Map of namespace authorization rule keys to primary keys"
  sensitive   = true
}

output "authorization_rule_secondary_keys" {
  value       = { for k, v in azurerm_relay_namespace_authorization_rule.main : k => v.secondary_key }
  description = "Map of namespace authorization rule keys to secondary keys"
  sensitive   = true
}

output "authorization_rule_primary_connection_strings" {
  value       = { for k, v in azurerm_relay_namespace_authorization_rule.main : k => v.primary_connection_string }
  description = "Map of namespace authorization rule keys to primary connection strings"
  sensitive   = true
}

output "authorization_rule_secondary_connection_strings" {
  value       = { for k, v in azurerm_relay_namespace_authorization_rule.main : k => v.secondary_connection_string }
  description = "Map of namespace authorization rule keys to secondary connection strings"
  sensitive   = true
}

##-----------------------------------------------------------------------------
## Hybrid Connections
##-----------------------------------------------------------------------------
output "hybrid_connection_ids" {
  value       = { for k, v in azurerm_relay_hybrid_connection.main : k => v.id }
  description = "Map of hybrid connection keys to their resource IDs"
}

output "hybrid_connection_names" {
  value       = { for k, v in azurerm_relay_hybrid_connection.main : k => v.name }
  description = "Map of hybrid connection keys to their names"
}

##-----------------------------------------------------------------------------
## Hybrid Connection Authorization Rules
##-----------------------------------------------------------------------------
output "hybrid_connection_authorization_rule_ids" {
  value       = { for k, v in azurerm_relay_hybrid_connection_authorization_rule.main : k => v.id }
  description = "Map of hybrid-connection authorization rule keys to their resource IDs"
}

output "hybrid_connection_authorization_rule_primary_keys" {
  value       = { for k, v in azurerm_relay_hybrid_connection_authorization_rule.main : k => v.primary_key }
  description = "Map of hybrid-connection authorization rule keys to primary keys"
  sensitive   = true
}

output "hybrid_connection_authorization_rule_secondary_keys" {
  value       = { for k, v in azurerm_relay_hybrid_connection_authorization_rule.main : k => v.secondary_key }
  description = "Map of hybrid-connection authorization rule keys to secondary keys"
  sensitive   = true
}

output "hybrid_connection_authorization_rule_primary_connection_strings" {
  value       = { for k, v in azurerm_relay_hybrid_connection_authorization_rule.main : k => v.primary_connection_string }
  description = "Map of hybrid-connection authorization rule keys to primary connection strings"
  sensitive   = true
}

output "hybrid_connection_authorization_rule_secondary_connection_strings" {
  value       = { for k, v in azurerm_relay_hybrid_connection_authorization_rule.main : k => v.secondary_connection_string }
  description = "Map of hybrid-connection authorization rule keys to secondary connection strings"
  sensitive   = true
}

##-----------------------------------------------------------------------------
## Private Endpoint
##-----------------------------------------------------------------------------
output "private_endpoint_id" {
  value       = try(azurerm_private_endpoint.pep[0].id, null)
  description = "The ID of the private endpoint"
}

output "private_endpoint_ip_address" {
  value       = try(azurerm_private_endpoint.pep[0].private_service_connection[0].private_ip_address, null)
  description = "The private IP address of the private endpoint"
}

##-----------------------------------------------------------------------------
## Diagnostic Setting
##-----------------------------------------------------------------------------
output "diagnostic_setting_id" {
  value       = try(azurerm_monitor_diagnostic_setting.diag[0].id, null)
  description = "The ID of the diagnostic setting"
}

