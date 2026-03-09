# GCP VPC peering requires a resource on each side (no auto-accept).
# export_custom_routes on the hub side ensures that BGP-learned routes
# (e.g. AWS CIDR via HA VPN) are propagated to the spoke VPC.

resource "google_compute_network_peering" "hub_to_spoke" {
  name         = "${var.peering_name}-hub-to-spoke"
  network      = var.network1_self_link
  peer_network = var.network2_self_link

  # Hub exports VPN-learned custom routes so spoke can reach AWS
  export_custom_routes = var.export_custom_routes_from_hub
  import_custom_routes = false
}

resource "google_compute_network_peering" "spoke_to_hub" {
  name         = "${var.peering_name}-spoke-to-hub"
  network      = var.network2_self_link
  peer_network = var.network1_self_link

  export_custom_routes = false
  # Spoke imports custom routes from hub (AWS CIDR routes for return traffic)
  import_custom_routes = var.export_custom_routes_from_hub

  # Peerings must be created sequentially
  depends_on = [google_compute_network_peering.hub_to_spoke]
}
