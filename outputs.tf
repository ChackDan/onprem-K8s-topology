output "racks" {
  description = "Rack inventory including ToR dual uplinks and blade capacity."
  value       = module.racks.racks
}

output "node_pools" {
  description = "Node pools with rack placement and redundant uplink attachment."
  value = {
    frontend = module.frontend_pool.nodes
    backend  = module.backend_pool.nodes
  }
}

output "cluster_inventory" {
  description = "Cluster-wide inventory suitable for later transformation into a bmctl or GKE on-prem config workflow."
  value       = module.inventory.inventory
}
