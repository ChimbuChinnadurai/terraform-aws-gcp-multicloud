# ─── AWS ─────────────────────────────────────────────────────────────────────

output "aws_vpc_id" {
  description = "AWS VPC ID"
  value       = module.aws_vpc.vpc_id
}

output "aws_vpc_subnet_id" {
  description = "AWS subnet ID"
  value       = module.aws_vpc.subnet_id
}

# ─── GCP VPC 1 (Hub) ─────────────────────────────────────────────────────────

output "gcp_vpc1_network_name" {
  description = "GCP hub VPC network name"
  value       = module.gcp_vpc1.network_name
}

output "gcp_vpc1_subnet_cidr" {
  description = "GCP hub VPC subnet CIDR"
  value       = module.gcp_vpc1.subnet_cidr
}

# ─── GCP VPC 2 (Spoke) ───────────────────────────────────────────────────────

output "gcp_vpc2_network_name" {
  description = "GCP spoke VPC network name"
  value       = module.gcp_vpc2.network_name
}

output "gcp_vpc2_subnet_cidr" {
  description = "GCP spoke VPC subnet CIDR"
  value       = module.gcp_vpc2.subnet_cidr
}

# ─── GCP Peering ─────────────────────────────────────────────────────────────

output "gcp_peering_hub_to_spoke" {
  description = "GCP hub→spoke peering name"
  value       = module.gcp_vpc_peering.hub_to_spoke_peering_name
}

output "gcp_peering_spoke_to_hub" {
  description = "GCP spoke→hub peering name"
  value       = module.gcp_vpc_peering.spoke_to_hub_peering_name
}

# ─── HA VPN ──────────────────────────────────────────────────────────────────

output "gcp_ha_vpn_gateway_ip0" {
  description = "GCP HA VPN Gateway interface 0 external IP"
  value       = module.ha_vpn.gcp_ha_vpn_gateway_ip0
}

output "gcp_ha_vpn_gateway_ip1" {
  description = "GCP HA VPN Gateway interface 1 external IP"
  value       = module.ha_vpn.gcp_ha_vpn_gateway_ip1
}

output "aws_vpn_connection1_id" {
  description = "AWS VPN connection 1 ID"
  value       = module.ha_vpn.aws_vpn_connection1_id
}

output "aws_vpn_connection2_id" {
  description = "AWS VPN connection 2 ID"
  value       = module.ha_vpn.aws_vpn_connection2_id
}

output "gcp_cloud_router_name" {
  description = "GCP Cloud Router name (for BGP inspection)"
  value       = module.ha_vpn.gcp_cloud_router_name
}

# ─── AWS Test Instance ───────────────────────────────────────────────────────

output "aws_test_instance_id" {
  description = "EC2 instance ID of the AWS test server"
  value       = module.aws_test_instance.instance_id
}

output "aws_test_instance_private_ip" {
  description = "Private IP of the AWS test server (reachable from GCP via VPN)"
  value       = module.aws_test_instance.private_ip
}

output "aws_test_instance_eice_id" {
  description = "EC2 Instance Connect Endpoint ID — use with 'aws ec2-instance-connect ssh'"
  value       = module.aws_test_instance.eice_id
}

output "aws_test_instance_private_key" {
  description = "Private SSH key for the AWS test instance (pipe to a .pem file)"
  value       = module.aws_test_instance.private_key_pem
  sensitive   = true
}

# ─── nginx Instance ───────────────────────────────────────────────────────────

output "nginx_instance_name" {
  description = "Name of the nginx compute instance"
  value       = module.nginx_instance.instance_name
}

output "nginx_internal_ip" {
  description = "Private IP of the nginx instance (reachable from AWS via VPN + peering)"
  value       = module.nginx_instance.internal_ip
}
