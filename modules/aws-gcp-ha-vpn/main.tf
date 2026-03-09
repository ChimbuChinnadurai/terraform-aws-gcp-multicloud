# ─────────────────────────────────────────────────────────────────────────────
# HA VPN: AWS ↔ GCP
#
# Topology (full 99.99% HA):
#
#   GCP HA VPN GW     External VPN GW         AWS
#   Interface 0  ──── ext-iface-0  ────  conn1 tunnel1
#   Interface 0  ──── ext-iface-1  ────  conn1 tunnel2
#   Interface 1  ──── ext-iface-2  ────  conn2 tunnel1
#   Interface 1  ──── ext-iface-3  ────  conn2 tunnel2
#
# 4 GCP tunnels + 4 BGP sessions = full redundancy on both sides.
# ─────────────────────────────────────────────────────────────────────────────

# ─── GCP: Cloud Router ───────────────────────────────────────────────────────

resource "google_compute_router" "this" {
  name    = "${var.name}-router"
  region  = var.gcp_region
  network = var.gcp_network_id

  bgp {
    asn            = var.gcp_bgp_asn
    advertise_mode = "CUSTOM"

    # Advertise all subnets in the hub VPC
    advertised_groups = ["ALL_SUBNETS"]

    # Also advertise additional CIDRs (e.g. spoke VPC subnet) to AWS
    dynamic "advertised_ip_ranges" {
      for_each = var.gcp_advertised_cidrs
      content {
        range = advertised_ip_ranges.value
      }
    }
  }
}

# ─── GCP: HA VPN Gateway ─────────────────────────────────────────────────────

resource "google_compute_ha_vpn_gateway" "this" {
  name    = "${var.name}-ha-vpn-gw"
  region  = var.gcp_region
  network = var.gcp_network_id
}

# ─── AWS: VPN Gateway ────────────────────────────────────────────────────────

resource "aws_vpn_gateway" "this" {
  vpc_id          = var.aws_vpc_id
  amazon_side_asn = var.aws_bgp_asn

  tags = { Name = "${var.name}-vgw" }
}

# Enable BGP route propagation to the AWS route table
resource "aws_vpn_gateway_route_propagation" "this" {
  vpn_gateway_id = aws_vpn_gateway.this.id
  route_table_id = var.aws_route_table_id
}

# ─── AWS: Customer Gateways (one per GCP HA VPN interface) ───────────────────

resource "aws_customer_gateway" "cgw1" {
  bgp_asn    = var.gcp_bgp_asn
  ip_address = google_compute_ha_vpn_gateway.this.vpn_interfaces[0].ip_address
  type       = "ipsec.1"

  tags = { Name = "${var.name}-cgw1" }
}

resource "aws_customer_gateway" "cgw2" {
  bgp_asn    = var.gcp_bgp_asn
  ip_address = google_compute_ha_vpn_gateway.this.vpn_interfaces[1].ip_address
  type       = "ipsec.1"

  tags = { Name = "${var.name}-cgw2" }
}

# ─── AWS: VPN Connections (BGP, dual-tunnel each) ────────────────────────────

resource "aws_vpn_connection" "conn1" {
  vpn_gateway_id      = aws_vpn_gateway.this.id
  customer_gateway_id = aws_customer_gateway.cgw1.id
  type                = "ipsec.1"
  static_routes_only  = false # BGP

  tunnel1_preshared_key = var.psk1
  tunnel2_preshared_key = var.psk2

  tags = { Name = "${var.name}-conn1" }
}

resource "aws_vpn_connection" "conn2" {
  vpn_gateway_id      = aws_vpn_gateway.this.id
  customer_gateway_id = aws_customer_gateway.cgw2.id
  type                = "ipsec.1"
  static_routes_only  = false # BGP

  tunnel1_preshared_key = var.psk3
  tunnel2_preshared_key = var.psk4

  tags = { Name = "${var.name}-conn2" }
}

# ─── GCP: External VPN Gateway (represents the AWS side) ─────────────────────
# FOUR_IPS_REDUNDANCY maps the 4 AWS tunnel endpoints (2 conns × 2 tunnels).

resource "google_compute_external_vpn_gateway" "aws" {
  name            = "${var.name}-aws-ext-gw"
  redundancy_type = "FOUR_IPS_REDUNDANCY"

  interface {
    id         = 0
    ip_address = aws_vpn_connection.conn1.tunnel1_address
  }
  interface {
    id         = 1
    ip_address = aws_vpn_connection.conn1.tunnel2_address
  }
  interface {
    id         = 2
    ip_address = aws_vpn_connection.conn2.tunnel1_address
  }
  interface {
    id         = 3
    ip_address = aws_vpn_connection.conn2.tunnel2_address
  }
}

# ─── GCP: VPN Tunnels (4 total, IKEv2 + BGP) ─────────────────────────────────

resource "google_compute_vpn_tunnel" "t1" {
  name                            = "${var.name}-t1"
  region                          = var.gcp_region
  vpn_gateway                     = google_compute_ha_vpn_gateway.this.id
  vpn_gateway_interface           = 0
  peer_external_gateway           = google_compute_external_vpn_gateway.aws.id
  peer_external_gateway_interface = 0
  router                          = google_compute_router.this.id
  shared_secret                   = var.psk1
  ike_version                     = 2
}

resource "google_compute_vpn_tunnel" "t2" {
  name                            = "${var.name}-t2"
  region                          = var.gcp_region
  vpn_gateway                     = google_compute_ha_vpn_gateway.this.id
  vpn_gateway_interface           = 0
  peer_external_gateway           = google_compute_external_vpn_gateway.aws.id
  peer_external_gateway_interface = 1
  router                          = google_compute_router.this.id
  shared_secret                   = var.psk2
  ike_version                     = 2
}

resource "google_compute_vpn_tunnel" "t3" {
  name                            = "${var.name}-t3"
  region                          = var.gcp_region
  vpn_gateway                     = google_compute_ha_vpn_gateway.this.id
  vpn_gateway_interface           = 1
  peer_external_gateway           = google_compute_external_vpn_gateway.aws.id
  peer_external_gateway_interface = 2
  router                          = google_compute_router.this.id
  shared_secret                   = var.psk3
  ike_version                     = 2
}

resource "google_compute_vpn_tunnel" "t4" {
  name                            = "${var.name}-t4"
  region                          = var.gcp_region
  vpn_gateway                     = google_compute_ha_vpn_gateway.this.id
  vpn_gateway_interface           = 1
  peer_external_gateway           = google_compute_external_vpn_gateway.aws.id
  peer_external_gateway_interface = 3
  router                          = google_compute_router.this.id
  shared_secret                   = var.psk4
  ike_version                     = 2
}

# ─── GCP: Cloud Router Interfaces & BGP Peers (one set per tunnel) ───────────
# CGW inside address  → GCP BGP IP  (ip_range on router interface, /30 CIDR)
# VGW inside address  → AWS BGP IP  (peer_ip_address on router peer)

resource "google_compute_router_interface" "ri1" {
  name       = "${var.name}-ri1"
  router     = google_compute_router.this.name
  region     = var.gcp_region
  ip_range   = "${aws_vpn_connection.conn1.tunnel1_cgw_inside_address}/30"
  vpn_tunnel = google_compute_vpn_tunnel.t1.name
}

resource "google_compute_router_peer" "rp1" {
  name                      = "${var.name}-rp1"
  router                    = google_compute_router.this.name
  region                    = var.gcp_region
  interface                 = google_compute_router_interface.ri1.name
  peer_ip_address           = aws_vpn_connection.conn1.tunnel1_vgw_inside_address
  peer_asn                  = var.aws_bgp_asn
  advertised_route_priority = 100
}

resource "google_compute_router_interface" "ri2" {
  name       = "${var.name}-ri2"
  router     = google_compute_router.this.name
  region     = var.gcp_region
  ip_range   = "${aws_vpn_connection.conn1.tunnel2_cgw_inside_address}/30"
  vpn_tunnel = google_compute_vpn_tunnel.t2.name
}

resource "google_compute_router_peer" "rp2" {
  name                      = "${var.name}-rp2"
  router                    = google_compute_router.this.name
  region                    = var.gcp_region
  interface                 = google_compute_router_interface.ri2.name
  peer_ip_address           = aws_vpn_connection.conn1.tunnel2_vgw_inside_address
  peer_asn                  = var.aws_bgp_asn
  advertised_route_priority = 100
}

resource "google_compute_router_interface" "ri3" {
  name       = "${var.name}-ri3"
  router     = google_compute_router.this.name
  region     = var.gcp_region
  ip_range   = "${aws_vpn_connection.conn2.tunnel1_cgw_inside_address}/30"
  vpn_tunnel = google_compute_vpn_tunnel.t3.name
}

resource "google_compute_router_peer" "rp3" {
  name                      = "${var.name}-rp3"
  router                    = google_compute_router.this.name
  region                    = var.gcp_region
  interface                 = google_compute_router_interface.ri3.name
  peer_ip_address           = aws_vpn_connection.conn2.tunnel1_vgw_inside_address
  peer_asn                  = var.aws_bgp_asn
  advertised_route_priority = 100
}

resource "google_compute_router_interface" "ri4" {
  name       = "${var.name}-ri4"
  router     = google_compute_router.this.name
  region     = var.gcp_region
  ip_range   = "${aws_vpn_connection.conn2.tunnel2_cgw_inside_address}/30"
  vpn_tunnel = google_compute_vpn_tunnel.t4.name
}

resource "google_compute_router_peer" "rp4" {
  name                      = "${var.name}-rp4"
  router                    = google_compute_router.this.name
  region                    = var.gcp_region
  interface                 = google_compute_router_interface.ri4.name
  peer_ip_address           = aws_vpn_connection.conn2.tunnel2_vgw_inside_address
  peer_asn                  = var.aws_bgp_asn
  advertised_route_priority = 100
}
