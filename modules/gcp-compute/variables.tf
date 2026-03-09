variable "instance_name" {
  description = "Name of the compute instance"
  type        = string
}

variable "zone" {
  description = "GCP zone for the instance"
  type        = string
}

variable "machine_type" {
  description = "GCP machine type"
  type        = string
  default     = "e2-micro"
}

variable "subnet_self_link" {
  description = "Subnet self link to attach the instance NIC"
  type        = string
}

variable "image_family" {
  description = "Compute image family"
  type        = string
  default     = "debian-12"
}

variable "image_project" {
  description = "Compute image project"
  type        = string
  default     = "debian-cloud"
}

variable "network_tags" {
  description = "Network tags for firewall rule targeting"
  type        = list(string)
  default     = []
}

variable "startup_script" {
  description = "Shell script to run on first boot"
  type        = string
  default     = ""
}

variable "enable_nat_gateway" {
  description = "Create a Cloud Router + NAT for outbound internet access (needed for apt-get without an external IP)"
  type        = bool
  default     = true
}

variable "region" {
  description = "GCP region (required when enable_nat_gateway = true)"
  type        = string
  default     = ""
}

variable "network_id" {
  description = "GCP network ID (required when enable_nat_gateway = true)"
  type        = string
  default     = ""
}
