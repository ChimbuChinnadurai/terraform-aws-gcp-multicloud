output "gcp_ha_vpn_gateway_ip0" {
  description = "GCP HA VPN Gateway external IP on interface 0"
  value       = google_compute_ha_vpn_gateway.this.vpn_interfaces[0].ip_address
}

output "gcp_ha_vpn_gateway_ip1" {
  description = "GCP HA VPN Gateway external IP on interface 1"
  value       = google_compute_ha_vpn_gateway.this.vpn_interfaces[1].ip_address
}

output "aws_vpn_connection1_id" {
  description = "AWS VPN connection 1 ID"
  value       = aws_vpn_connection.conn1.id
}

output "aws_vpn_connection2_id" {
  description = "AWS VPN connection 2 ID"
  value       = aws_vpn_connection.conn2.id
}

output "gcp_cloud_router_name" {
  description = "GCP Cloud Router name"
  value       = google_compute_router.this.name
}
