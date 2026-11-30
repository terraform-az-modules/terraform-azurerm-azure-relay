provider "azurerm" {
  features {}
}

##-----------------------------------------------------------------------------
## Resource Group module call
##-----------------------------------------------------------------------------
module "resource_group" {
  source      = "terraform-az-modules/resource-group/azurerm"
  version     = "1.0.3"
  name        = "core"
  environment = "dev"
  location    = "canadacentral"
  label_order = ["name", "environment", "location"]

}

##-----------------------------------------------------------------------------
## Azure Relay with Hybrid Connections and least-privilege SAS rules
##-----------------------------------------------------------------------------
module "relay" {
  source              = "../../"
  name                = "core"
  environment         = "dev"
  location            = module.resource_group.resource_group_location
  resource_group_name = module.resource_group.resource_group_name

  # Namespace-level SAS: send-only for cloud publishers
  authorization_rules = {
    sender = {
      listen = false
      send   = true
      manage = false
    }
  }

  # Hybrid connections with per-connection SAS rules
  hybrid_connections = {
    onprem-sql = {
      requires_client_authorization = true
      user_metadata                 = "on-premises SQL listener"
      authorization_rules = {
        listener = {
          listen = true
          send   = false
          manage = false
        }
        sender = {
          listen = false
          send   = true
          manage = false
        }
      }
    }
    onprem-api = {
      requires_client_authorization = true
      user_metadata                 = "on-premises API listener"
      authorization_rules = {
        listener = {
          listen = true
          send   = false
          manage = false
        }
      }
    }
  }

  enable_private_endpoint = false
  enable_diagnostic       = false

}
