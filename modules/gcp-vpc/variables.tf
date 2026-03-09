variable "network_name" {
  description = "Name of the GCP VPC network"
  type        = string
}

variable "subnet_name" {
  description = "Name of the GCP subnet"
  type        = string
}

variable "subnet_cidr" {
  description = "CIDR block for the GCP subnet"
  type        = string
}

variable "region" {
  description = "GCP region for the subnet"
  type        = string
}
