locals {
  base_nodes = [
    for i in range(0, var.node_count) : {
      name  = format("%s-%s-%02d", var.cluster_name, var.pool_name, i + 1)
      pool  = var.pool_name
      role  = var.role_label

      rack_id = element(var.rack_assigned, i)

      network = {
        uplink_a = var.uplink_a_name
        uplink_b = var.uplink_b_name
      }

      serial_number = null

      gke_bare_metal = {
        node_ip          = null
        node_ip_uplink_a = null
        node_ip_uplink_b = null
        bmc_ip           = null
      }
    }
  ]

  nodes = [
    for n in local.base_nodes : merge(
      n,
      {
        serial_number = try(var.node_overrides[n.name].serial_number, n.serial_number)
        gke_bare_metal = merge(
          n.gke_bare_metal,
          {
            node_ip          = try(var.node_overrides[n.name].node_ip, n.gke_bare_metal.node_ip)
            node_ip_uplink_a = try(var.node_overrides[n.name].node_ip_uplink_a, n.gke_bare_metal.node_ip_uplink_a)
            node_ip_uplink_b = try(var.node_overrides[n.name].node_ip_uplink_b, n.gke_bare_metal.node_ip_uplink_b)
            bmc_ip           = try(var.node_overrides[n.name].bmc_ip, n.gke_bare_metal.bmc_ip)
          }
        )
      }
    )
  ]
}
