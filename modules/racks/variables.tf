variable "rack_ids" {
  type        = list(string)
  description = "List of rack identifiers."
}

variable "tor_uplink_a_name" {
  type        = string
  description = "Name for physical uplink A from each rack ToR."
}

variable "tor_uplink_b_name" {
  type        = string
  description = "Name for physical uplink B from each rack ToR."
}

variable "frontend_capacity" {
  type        = number
  description = "Frontend blade capacity per rack."
}

variable "backend_capacity" {
  type        = number
  description = "Backend blade capacity per rack."
}
