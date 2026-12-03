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

output "primary_connection_string" {
  value       = module.relay.primary_connection_string
  description = "The primary connection string for RootManageSharedAccessKey"
  sensitive   = true
}

output "secondary_connection_string" {
  value       = module.relay.secondary_connection_string
  description = "The secondary connection string for RootManageSharedAccessKey"
  sensitive   = true
}
