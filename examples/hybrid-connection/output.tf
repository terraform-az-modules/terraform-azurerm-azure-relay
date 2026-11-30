output "id" {
  value       = module.relay.id
  description = "The ID of the Azure Relay Namespace"
}

output "name" {
  value       = module.relay.name
  description = "The name of the Azure Relay Namespace"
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

output "hybrid_connection_authorization_rule_primary_connection_strings" {
  value       = module.relay.hybrid_connection_authorization_rule_primary_connection_strings
  description = "Map of hybrid-connection authorization rule primary connection strings"
  sensitive   = true
}
