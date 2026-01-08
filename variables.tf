variable "cluster_name" {
  type        = string
  description = "Name of the on-prem Kubernetes cluster (future GKE on-prem bare metal target)."
  default     = "onprem-gke-bm"
}

variable "rack_count" {
  type        = number
  description = "Number of racks in the data center row."
  default     = 10
}

variable "frontend_nodes_total" {
  type        = number
  description = "Total number of frontend worker nodes."
  default     = 5
}

variable "backend_nodes_total" {
  type        = number
  description = "Total number of backend worker nodes."
  default     = 10
}

variable "rack_blade_capacity" {
  type = object({
    frontend = number
    backend  = number
  })
  description = "Per-rack blade capacity for frontend and backend."
  default = {
    frontend = 5
    backend  = 5
  }
}

variable "tor_uplinks" {
  type = object({
    uplink_a = string
    uplink_b = string
  })
  description = "Two physical uplinks from each rack ToR for redundancy."
  default = {
    uplink_a = "uplink-a"
    uplink_b = "uplink-b"
  }
}

variable "frontend_node_overrides" {
  type = map(object({
    serial_number    = optional(string)
    bmc_ip           = optional(string)
    node_ip          = optional(string)
    node_ip_uplink_a = optional(string)
    node_ip_uplink_b = optional(string)
  }))
  description = "Optional per-node overrides for frontend nodes keyed by node name."
  default     = {}
}

variable "backend_node_overrides" {
  type = map(object({
    serial_number    = optional(string)
    bmc_ip           = optional(string)
    node_ip          = optional(string)
    node_ip_uplink_a = optional(string)
    node_ip_uplink_b = optional(string)
  }))
  description = "Optional per-node overrides for backend nodes keyed by node name."
  default     = {}
}
