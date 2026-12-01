##-----------------------------------------------------------------------------
## Naming convention
##-----------------------------------------------------------------------------
variable "custom_name" {
  type        = string
  default     = null
  description = "Override default naming convention"
}

variable "resource_position_prefix" {
  type        = bool
  default     = true
  description = <<EOT
Controls the placement of the resource type keyword (e.g., "relay", "pe") in the resource name.

- If true, the keyword is prepended: "relay-core-dev".
- If false, the keyword is appended: "core-dev-relay".

This helps maintain naming consistency based on organizational preferences.
EOT
}

##-----------------------------------------------------------------------------
## Labels
##-----------------------------------------------------------------------------
variable "name" {
  type        = string
  default     = "core"
  description = "Name  (e.g. `app` or `cluster`)."
}

variable "environment" {
  type        = string
  default     = "dev"
  description = "Environment (e.g. `prod`, `dev`, `staging`)."
}

variable "managedby" {
  type        = string
  default     = "terraform-az-modules"
  description = "ManagedBy, eg 'terraform-az-modules'."
}

variable "extra_tags" {
  type        = map(string)
  default     = null
  description = "Variable to pass extra tags."
}

variable "repository" {
  type        = string
  default     = "https://github.com/terraform-az-modules/terraform-azurerm-azure-relay"
  description = "Terraform current module repo"

  validation {
    condition     = can(regex("^https://", var.repository))
    error_message = "The module-repo value must be a valid Git repo link."
  }
}

variable "location" {
  type        = string
  default     = null
  description = "The location/region where the Azure Relay Namespace is created. Changing this forces a new resource to be created."
}

variable "deployment_mode" {
  type        = string
  default     = "terraform"
  description = "Specifies how the infrastructure/resource is deployed"
}

variable "label_order" {
  type        = list(any)
  default     = ["name", "environment", "location"]
  description = "The order of labels used to construct resource names or tags. If not specified, defaults to ['name', 'environment', 'location']."
}

##-----------------------------------------------------------------------------
## Global Variables
##-----------------------------------------------------------------------------
variable "enable" {
  type        = bool
  default     = true
  description = "Set to false to prevent the module from creating any resources."
}

variable "resource_group_name" {
  type        = string
  default     = null
  description = "The name of the resource group in which to create the Azure Relay Namespace."
}

##-----------------------------------------------------------------------------
## Azure Relay Namespace Configuration
##-----------------------------------------------------------------------------
variable "sku_name" {
  type        = string
  default     = "Standard"
  description = "The name of the SKU to use for the Azure Relay Namespace. At this time the only supported value is Standard."

  validation {
    condition     = var.sku_name == "Standard"
    error_message = "sku_name must be Standard (the only SKU currently supported by Azure Relay)."
  }
}

variable "timeouts" {
  type = object({
    create = optional(string)
    read   = optional(string)
    update = optional(string)
    delete = optional(string)
  })
  default     = null
  description = "Timeouts for the Azure Relay Namespace resource (create/read/update/delete)."
}

##-----------------------------------------------------------------------------
## Namespace Authorization Rules (SAS)
##-----------------------------------------------------------------------------
variable "authorization_rules" {
  type = map(object({
    name   = optional(string)
    listen = optional(bool, false)
    send   = optional(bool, false)
    manage = optional(bool, false)
  }))
  default     = {}
  description = <<EOT
Map of namespace-level Shared Access Signature (SAS) authorization rules.

Each entry:
- name   – Rule name (defaults to the map key). Changing forces a new rule.
- listen – Grant Listen permission (default false).
- send   – Grant Send permission (default false).
- manage – Grant Manage permission (requires listen and send both true).

Prefer least-privilege rules (e.g. listen-only for on-prem listeners) over sharing RootManageSharedAccessKey.
EOT

  validation {
    condition     = alltrue([for r in values(var.authorization_rules) : !r.manage || (r.listen && r.send)])
    error_message = "manage = true requires listen = true and send = true."
  }
}

##-----------------------------------------------------------------------------
## Hybrid Connections
##-----------------------------------------------------------------------------
variable "hybrid_connections" {
  type = map(object({
    name                          = optional(string)
    requires_client_authorization = optional(bool, true)
    user_metadata                 = optional(string)
    authorization_rules = optional(map(object({
      name   = optional(string)
      listen = optional(bool, false)
      send   = optional(bool, false)
      manage = optional(bool, false)
    })), {})
  }))
  default     = {}
  description = <<EOT
Map of Hybrid Connections to create under the Relay Namespace.

Each entry:
- name                          – Connection name (defaults to the map key). Changing forces a new resource.
- requires_client_authorization – Require client auth (default true). Changing forces a new resource.
- user_metadata                 – Optional free-form metadata string.
- authorization_rules           – Optional map of SAS rules scoped to this hybrid connection
                                  (same shape as var.authorization_rules).
EOT

  validation {
    condition = alltrue(flatten([
      for hc in values(var.hybrid_connections) : [
        for r in values(hc.authorization_rules) : !r.manage || (r.listen && r.send)
      ]
    ]))
    error_message = "hybrid_connections[*].authorization_rules: manage = true requires listen = true and send = true."
  }
}

##-----------------------------------------------------------------------------
## Azure RBAC Role Assignments
##-----------------------------------------------------------------------------
variable "role_assignments" {
  type = map(object({
    role_definition_name = string
    principal_id         = string
  }))
  default     = {}
  description = <<EOT
Map of Azure RBAC role assignments to create on the Relay Namespace.

Built-in Azure Relay roles:
- Azure Relay Owner
- Azure Relay Listener
- Azure Relay Sender

Each entry:
- role_definition_name – Built-in or custom role name.
- principal_id         – Object ID of the user, group, SP, or managed identity.
EOT
}

##-----------------------------------------------------------------------------
## Private Endpoint & DNS Configuration
##-----------------------------------------------------------------------------
variable "enable_private_endpoint" {
  type        = bool
  default     = false
  description = "Enable private endpoint for the Azure Relay Namespace. Private Link uses subresource 'namespace' and DNS zone privatelink.servicebus.windows.net."
}

variable "private_dns_zone_ids" {
  type        = string
  default     = null
  description = "The ID of the private DNS zone (privatelink.servicebus.windows.net) to associate with the private endpoint."
}

variable "private_endpoint_location" {
  type        = string
  default     = null
  description = "Azure region for the private endpoint. When null, uses var.location (same region as the Relay Namespace)."
}

variable "private_endpoint_subnet_id" {
  type        = string
  default     = null
  description = "Subnet ID for the private endpoint. Required when enable_private_endpoint is true."
}

##-----------------------------------------------------------------------------
## Diagnostic Settings & Monitoring
##-----------------------------------------------------------------------------
variable "enable_diagnostic" {
  type        = bool
  default     = false
  description = "Enable diagnostic settings for the Azure Relay Namespace."
}

variable "log_analytics_workspace_id" {
  type        = string
  default     = null
  description = "Log Analytics Workspace ID for diagnostics."
}

variable "storage_account_id" {
  type        = string
  default     = null
  description = "Storage account ID for diagnostic settings destination."
}

variable "metric_enabled" {
  type        = bool
  default     = true
  description = "Boolean flag to specify whether Metrics should be enabled. Defaults to true."
}

variable "logs" {
  type = list(object({
    category_group = optional(string)
    category       = optional(string)
  }))
  default = [
    {
      category_group = "allLogs"
    }
  ]
  description = "List of log configurations for diagnostic settings. Each object can specify either category_group or category."
}
