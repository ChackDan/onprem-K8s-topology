locals {
  rack_ids = [for i in range(1, var.rack_count + 1) : format("rack-%02d", i)]

  frontend_rack_assignment = [
    for i in range(0, var.frontend_nodes_total) :
    element(local.rack_ids, i % length(local.rack_ids))
  ]

  backend_rack_assignment = [
    for i in range(0, var.backend_nodes_total) :
    element(local.rack_ids, i % length(local.rack_ids))
  ]

  frontend_count_by_rack = {
    for r in local.rack_ids : r =>
    length([for x in local.frontend_rack_assignment : x if x == r])
  }

  backend_count_by_rack = {
    for r in local.rack_ids : r =>
    length([for x in local.backend_rack_assignment : x if x == r])
  }

  _validate_frontend_capacity = [
    for r, c in local.frontend_count_by_rack :
    r if c > var.rack_blade_capacity.frontend
  ]

  _validate_backend_capacity = [
    for r, c in local.backend_count_by_rack :
    r if c > var.rack_blade_capacity.backend
  ]
}

resource "null_resource" "validate_capacity" {
  triggers = {
    cluster_name = var.cluster_name
  }

  lifecycle {
    precondition {
      condition     = length(local._validate_frontend_capacity) == 0
      error_message = "Frontend blade capacity exceeded in racks: ${join(", ", local._validate_frontend_capacity)}"
    }
    precondition {
      condition     = length(local._validate_backend_capacity) == 0
      error_message = "Backend blade capacity exceeded in racks: ${join(", ", local._validate_backend_capacity)}"
    }
  }
}

module "racks" {
  source = "./modules/racks"

  rack_ids          = local.rack_ids
  tor_uplink_a_name = var.tor_uplinks.uplink_a
  tor_uplink_b_name = var.tor_uplinks.uplink_b

  frontend_capacity = var.rack_blade_capacity.frontend
  backend_capacity  = var.rack_blade_capacity.backend
}

module "frontend_pool" {
  source = "./modules/node_pool"

  cluster_name = var.cluster_name
  pool_name    = "frontend"
  role_label   = "frontend"
  node_count   = var.frontend_nodes_total

  rack_ids      = local.rack_ids
  rack_assigned = local.frontend_rack_assignment

  uplink_a_name = var.tor_uplinks.uplink_a
  uplink_b_name = var.tor_uplinks.uplink_b

  node_overrides = var.frontend_node_overrides

  depends_on = [null_resource.validate_capacity]
}

module "backend_pool" {
  source = "./modules/node_pool"

  cluster_name = var.cluster_name
  pool_name    = "backend"
  role_label   = "backend"
  node_count   = var.backend_nodes_total

  rack_ids      = local.rack_ids
  rack_assigned = local.backend_rack_assignment

  uplink_a_name = var.tor_uplinks.uplink_a
  uplink_b_name = var.tor_uplinks.uplink_b

  node_overrides = var.backend_node_overrides

  depends_on = [null_resource.validate_capacity]
}

module "inventory" {
  source = "./modules/cluster_inventory"

  cluster_name = var.cluster_name

  racks = module.racks.racks

  node_pools = {
    frontend = module.frontend_pool.nodes
    backend  = module.backend_pool.nodes
  }
}
