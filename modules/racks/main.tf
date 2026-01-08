locals {
  racks = {
    for r in var.rack_ids : r => {
      rack_id = r
      tor = {
        uplink_a = var.tor_uplink_a_name
        uplink_b = var.tor_uplink_b_name
      }
      blade_capacity = {
        frontend = var.frontend_capacity
        backend  = var.backend_capacity
      }
    }
  }
}
