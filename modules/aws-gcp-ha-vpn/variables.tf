# ─── GCP Side ────────────────────────────────────────────────────────────────

variable "name" {
  description = "Base name prefix for all VPN resources"
  type        = string
}

variable "gcp_region" {
  description = "GCP region for VPN resources"
  type        = string
}

variable "gcp_network_id" {
  description = "GCP hub VPC network self link"
  type        = string
}

variable "gcp_bgp_asn" {
  description = "BGP ASN for the GCP Cloud Router"
  type        = number
}

variable "gcp_advertised_cidrs" {
  description = "List of CIDRs to advertise from GCP to AWS via BGP (in addition to ALL_SUBNETS). Include the spoke VPC subnet here."
  type        = list(string)
  default     = []
}

# ─── AWS Side ────────────────────────────────────────────────────────────────

variable "aws_vpc_id" {
  description = "AWS VPC ID to attach the VPN gateway"
  type        = string
}

variable "aws_route_table_id" {
  description = "AWS route table to enable VPN route propagation"
  type        = string
}

variable "aws_bgp_asn" {
  description = "BGP ASN for the AWS VPN Gateway (amazon_side_asn)"
  type        = number
}

# ─── PSKs (one per tunnel, 4 tunnels total) ──────────────────────────────────
# AWS conn1: psk1 (tunnel1), psk2 (tunnel2)
# AWS conn2: psk3 (tunnel1), psk4 (tunnel2)

variable "psk1" {
  description = "Pre-shared key for tunnel 1 (AWS conn1 t1 ↔ GCP IF0)"
  type        = string
  sensitive   = true
}

variable "psk2" {
  description = "Pre-shared key for tunnel 2 (AWS conn1 t2 ↔ GCP IF0)"
  type        = string
  sensitive   = true
}

variable "psk3" {
  description = "Pre-shared key for tunnel 3 (AWS conn2 t1 ↔ GCP IF1)"
  type        = string
  sensitive   = true
}

variable "psk4" {
  description = "Pre-shared key for tunnel 4 (AWS conn2 t2 ↔ GCP IF1)"
  type        = string
  sensitive   = true
}
