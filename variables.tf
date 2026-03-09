# ─── Cloud Provider Config ────────────────────────────────────────────────────

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "gcp_project_id" {
  description = "GCP project ID"
  type        = string
}

variable "gcp_region" {
  description = "GCP region"
  type        = string
}

variable "gcp_zone" {
  description = "GCP zone for compute instances (must be within gcp_region)"
  type        = string
}

variable "common_tags" {
  description = "Tags applied to all AWS resources"
  type        = map(string)
  default     = {}
}

# ─── AWS VPC ─────────────────────────────────────────────────────────────────

variable "aws_vpc_name" {
  description = "Name of the AWS VPC"
  type        = string
}

variable "aws_vpc_cidr" {
  description = "CIDR block for the AWS VPC (must not overlap with GCP VPCs)"
  type        = string
}

variable "aws_vpc_subnet_cidr" {
  description = "CIDR block for the AWS subnet"
  type        = string
}

variable "aws_vpc_subnet_az" {
  description = "Availability zone for the AWS subnet"
  type        = string
}

# ─── GCP VPC 1 — Hub (VPN terminates here) ───────────────────────────────────

variable "gcp_vpc1_name" {
  description = "Name of the GCP hub VPC (VPN endpoint)"
  type        = string
}

variable "gcp_vpc1_subnet_name" {
  description = "Subnet name within GCP VPC 1"
  type        = string
}

variable "gcp_vpc1_subnet_cidr" {
  description = "Subnet CIDR within GCP VPC 1"
  type        = string
}

# ─── GCP VPC 2 — Spoke (nginx instance lives here) ───────────────────────────

variable "gcp_vpc2_name" {
  description = "Name of the GCP spoke VPC (hosts the nginx instance)"
  type        = string
}

variable "gcp_vpc2_subnet_name" {
  description = "Subnet name within GCP VPC 2"
  type        = string
}

variable "gcp_vpc2_subnet_cidr" {
  description = "Subnet CIDR within GCP VPC 2"
  type        = string
}

# ─── GCP VPC Peering ─────────────────────────────────────────────────────────

variable "gcp_peering_name" {
  description = "Base name for the GCP VPC peering pair"
  type        = string
  default     = "hub-spoke-peering"
}

# ─── HA VPN ──────────────────────────────────────────────────────────────────

variable "vpn_name" {
  description = "Base name prefix for all HA VPN resources"
  type        = string
  default     = "aws-gcp-ha-vpn"
}

variable "gcp_bgp_asn" {
  description = "BGP ASN for the GCP Cloud Router"
  type        = number
  default     = 65001
}

variable "aws_bgp_asn" {
  description = "BGP ASN for the AWS VPN Gateway (amazon_side_asn). Use a private ASN."
  type        = number
  default     = 64512
}

# Four PSKs — one per IPSec tunnel (AWS conn1-t1, conn1-t2, conn2-t1, conn2-t2)
variable "vpn_psk1" {
  description = "Pre-shared key for HA VPN tunnel 1"
  type        = string
  sensitive   = true
}

variable "vpn_psk2" {
  description = "Pre-shared key for HA VPN tunnel 2"
  type        = string
  sensitive   = true
}

variable "vpn_psk3" {
  description = "Pre-shared key for HA VPN tunnel 3"
  type        = string
  sensitive   = true
}

variable "vpn_psk4" {
  description = "Pre-shared key for HA VPN tunnel 4"
  type        = string
  sensitive   = true
}

# ─── nginx Instance ───────────────────────────────────────────────────────────

variable "nginx_instance_name" {
  description = "Name of the Debian/nginx compute instance in GCP VPC 2"
  type        = string
  default     = "nginx-server"
}

variable "nginx_machine_type" {
  description = "GCP machine type for the nginx instance"
  type        = string
  default     = "e2-micro"
}

variable "nginx_network_tag" {
  description = "Network tag applied to the nginx instance (used by firewall rules)"
  type        = string
  default     = "nginx-server"
}

variable "allowed_ssh_cidrs" {
  description = "CIDRs allowed to SSH into the nginx instance (default: Google IAP range)"
  type        = list(string)
  default     = ["35.235.240.0/20"]
}

# ─── AWS Test EC2 Instance ────────────────────────────────────────────────────

variable "aws_test_instance_name" {
  description = "Name tag for the AWS Debian/nginx test instance"
  type        = string
  default     = "aws-test-server"
}

variable "aws_test_instance_type" {
  description = "EC2 instance type for the test instance"
  type        = string
  default     = "t3.micro"
}
