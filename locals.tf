##-----------------------------------------------------------------------------
## Locals
##-----------------------------------------------------------------------------
locals {
  name = var.custom_name != null ? var.custom_name : module.labels.id

  # Flatten hybrid-connection authorization rules for for_each
  hybrid_connection_authorization_rules = flatten([
    for hc_key, hc in var.hybrid_connections : [
      for rule_key, rule in try(hc.authorization_rules, {}) : {
        key                    = "${hc_key}/${rule_key}"
        hybrid_connection_key  = hc_key
        hybrid_connection_name = coalesce(hc.name, hc_key)
        rule_name              = coalesce(rule.name, rule_key)
        listen                 = try(rule.listen, false)
        send                   = try(rule.send, false)
        manage                 = try(rule.manage, false)
      }
    ]
  ])
}