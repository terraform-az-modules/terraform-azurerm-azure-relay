output "id" {
  value       = module.relay.id
  description = "The ID of the Azure Relay Namespace"
}

output "name" {
  value       = module.relay.name
  description = "The name of the Azure Relay Namespace"
}

output "location" {
  value       = module.relay.location
  description = "The Azure Region of the Azure Relay Namespace"
}

output "resource_group_name" {
  value       = module.relay.resource_group_name
  description = "The Resource Group of the Azure Relay Namespace"
}

output "sku_name" {
  value       = module.relay.sku_name
  description = "The SKU name of the Azure Relay Namespace"
}

output "metric_id" {
  value       = module.relay.metric_id
  description = "The Identifier for Azure Insights metrics"
}

output "hybrid_connection_ids" {
  value       = module.relay.hybrid_connection_ids
  description = "Map of hybrid connection keys to their resource IDs"
}

output "hybrid_connection_names" {
  value       = module.relay.hybrid_connection_names
  description = "Map of hybrid connection keys to their names"
}

output "authorization_rule_ids" {
  value       = module.relay.authorization_rule_ids
  description = "Map of namespace authorization rule keys to their resource IDs"
}

output "hybrid_connection_authorization_rule_ids" {
  value       = module.relay.hybrid_connection_authorization_rule_ids
  description = "Map of hybrid-connection authorization rule keys to their resource IDs"
}

output "private_endpoint_id" {
  value       = module.relay.private_endpoint_id
  description = "The ID of the private endpoint"
}

output "private_endpoint_ip_address" {
  value       = module.relay.private_endpoint_ip_address
  description = "The private IP address of the private endpoint"
}

output "diagnostic_setting_id" {
  value       = module.relay.diagnostic_setting_id
  description = "The ID of the diagnostic setting"
}

output "primary_connection_string" {
  value       = module.relay.primary_connection_string
  description = "The primary connection string for RootManageSharedAccessKey"
  sensitive   = true
}

output "authorization_rule_primary_connection_strings" {
  value       = module.relay.authorization_rule_primary_connection_strings
  description = "Map of namespace authorization rule primary connection strings"
  sensitive   = true
}

output "hybrid_connection_authorization_rule_primary_connection_strings" {
  value       = module.relay.hybrid_connection_authorization_rule_primary_connection_strings
  description = "Map of hybrid-connection authorization rule primary connection strings"
  sensitive   = true
}
