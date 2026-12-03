<!-- BEGIN_TF_DOCS -->

# Azure Relay Hybrid Connections

This example creates an Azure Relay namespace with multiple hybrid connections and least-privilege, per-connection SAS authorization rules.

## Modules

| Name | Source | Version |
|------|--------|---------|
| resource_group | terraform-az-modules/resource-group/azurerm | 1.0.3 |
| relay | ../../ | n/a |

## Outputs

| Name | Description |
|------|-------------|
| `id` | The Relay namespace ID. |
| `name` | The Relay namespace name. |
| `hybrid_connection_ids` | Hybrid connection IDs keyed by connection key. |
| `hybrid_connection_names` | Hybrid connection names keyed by connection key. |
| `authorization_rule_ids` | Namespace authorization rule IDs keyed by rule key. |
| `hybrid_connection_authorization_rule_ids` | Hybrid connection authorization rule IDs keyed by connection and rule key. |
| `hybrid_connection_authorization_rule_primary_connection_strings` | Sensitive primary connection strings keyed by connection and rule key. |

<!-- END_TF_DOCS -->
