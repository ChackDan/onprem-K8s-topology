variable "cluster_name" {
  type        = string
  description = "Cluster name."
}

variable "pool_name" {
  type        = string
  description = "Node pool name."
}

variable "role_label" {
  type        = string
  description = "Role label for nodes."
}

variable "node_count" {
  type        = number
  description = "Number of nodes in this pool."
}

variable "rack_ids" {
  type        = list(string)
  description = "All rack IDs in the environment."
}

variable "rack_assigned" {
  type        = list(string)
  description = "Precomputed rack assignment for each node index (0..node_count-1)."
}

variable "uplink_a_name" {
  type        = string
  description = "Name of uplink A (redundant network)."
}

variable "uplink_b_name" {
  type        = string
  description = "Name of uplink B (redundant network)."
}

variable "node_overrides" {
  type = map(object({
    serial_number    = optional(string)
    bmc_ip           = optional(string)
    node_ip          = optional(string)
    node_ip_uplink_a = optional(string)
    node_ip_uplink_b = optional(string)
  }))
  description = "Optional per-node metadata keyed by node name."
  default     = {}
}
