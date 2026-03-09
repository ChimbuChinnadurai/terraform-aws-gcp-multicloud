variable "peering_name" {
  description = "Base name for the two peering resources"
  type        = string
}

variable "network1_self_link" {
  description = "Self link of the first GCP network (hub/VPN side)"
  type        = string
}

variable "network2_self_link" {
  description = "Self link of the second GCP network (spoke side)"
  type        = string
}

variable "export_custom_routes_from_hub" {
  description = "Whether the hub (VPN) VPC exports custom routes (e.g. BGP-learned AWS routes) to the spoke VPC"
  type        = bool
  default     = true
}
