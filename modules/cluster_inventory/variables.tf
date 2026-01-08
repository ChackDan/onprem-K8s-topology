variable "cluster_name" {
  type        = string
  description = "Cluster name."
}

variable "racks" {
  type        = map(any)
  description = "Rack inventory keyed by rack id."
}

variable "node_pools" {
  type        = map(list(any))
  description = "Node pools keyed by pool name."
}
