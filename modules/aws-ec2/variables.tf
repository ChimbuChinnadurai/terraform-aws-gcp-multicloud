variable "instance_name" {
  description = "Name tag for the EC2 instance and related resources"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "vpc_id" {
  description = "VPC ID to launch the instance into"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR of the AWS VPC (used to allow intra-VPC traffic)"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for the instance and the EICE endpoint"
  type        = string
}

variable "allowed_ingress_cidrs" {
  description = "Additional CIDRs allowed to reach the instance on HTTP/ICMP (e.g. GCP VPC subnets)"
  type        = list(string)
  default     = []
}
