locals {
  inventory = {
    cluster_name = var.cluster_name
    target       = "gke-onprem-bare-metal"

    racks      = var.racks
    node_pools = var.node_pools

    totals = {
      racks = length(keys(var.racks))
      nodes = sum([for _, nodes in var.node_pools : length(nodes)])
    }
  }
}
