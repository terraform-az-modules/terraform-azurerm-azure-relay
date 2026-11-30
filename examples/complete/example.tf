provider "azurerm" {
  features {}
}

data "azurerm_client_config" "current_client_config" {}

##-----------------------------------------------------------------------------
## Resource Group module call
## Resource group in which all resources will be deployed.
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
## Virtual Network module call
##-----------------------------------------------------------------------------
module "vnet" {
  source              = "terraform-az-modules/vnet/azurerm"
  version             = "1.0.3"
  name                = "core"
  environment         = "dev"
  label_order         = ["name", "environment", "location"]
  resource_group_name = module.resource_group.resource_group_name
  location            = module.resource_group.resource_group_location
  address_spaces      = ["10.0.0.0/16"]

}

##-----------------------------------------------------------------------------
## Subnet module call
##-----------------------------------------------------------------------------
module "subnet" {
  source               = "terraform-az-modules/subnet/azurerm"
  version              = "1.0.3"
  environment          = "dev"
  label_order          = ["name", "environment", "location"]
  resource_group_name  = module.resource_group.resource_group_name
  location             = module.resource_group.resource_group_location
  virtual_network_name = module.vnet.vnet_name
  subnets = [
    {
      name            = "subnet1"
      subnet_prefixes = ["10.0.1.0/24"]
    }
  ]

}

##-----------------------------------------------------------------------------
## Log Analytics module call
##-----------------------------------------------------------------------------
module "log-analytics" {
  source                      = "terraform-az-modules/log-analytics/azurerm"
  version                     = "2.1.0"
  name                        = "core"
  environment                 = "dev"
  label_order                 = ["name", "environment", "location"]
  log_analytics_workspace_sku = "PerGB2018"
  resource_group_name         = module.resource_group.resource_group_name
  location                    = module.resource_group.resource_group_location

}

##-----------------------------------------------------------------------------
## Private DNS Zone module call
## Azure Relay Private Link uses privatelink.servicebus.windows.net
##-----------------------------------------------------------------------------
module "private_dns_zone" {
  source              = "terraform-az-modules/private-dns/azurerm"
  version             = "1.0.8"
  name                = "core"
  environment         = "dev"
  label_order         = ["name", "environment", "location"]
  resource_group_name = module.resource_group.resource_group_name
  location            = module.resource_group.resource_group_location
  private_dns_config = [
    {
      resource_type = "azure_relay"
      vnet_ids      = [module.vnet.vnet_id]
    }
  ]

}

##-----------------------------------------------------------------------------
## Azure Relay module call – complete (PE + diagnostics + hybrid + RBAC)
##-----------------------------------------------------------------------------
module "relay" {
  depends_on                 = [module.private_dns_zone]
  source                     = "../../"
  name                       = "core"
  environment                = "dev"
  location                   = module.resource_group.resource_group_location
  resource_group_name        = module.resource_group.resource_group_name
  enable_private_endpoint    = true
  private_dns_zone_ids       = module.private_dns_zone.private_dns_zone_ids.azure_relay
  subnet_id                  = module.subnet.subnet_ids.subnet1
  enable_diagnostic          = true
  log_analytics_workspace_id = module.log-analytics.workspace_id
  logs = [
    {
      category_group = "allLogs"
    }
  ]

  authorization_rules = {
    sender = {
      listen = false
      send   = true
      manage = false
    }
  }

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
  }

  role_assignments = {
    current_user_owner = {
      role_definition_name = "Azure Relay Owner"
      principal_id         = data.azurerm_client_config.current_client_config.object_id
    }
  }

}
