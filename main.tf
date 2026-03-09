# ─────────────────────────────────────────────────────────────────────────────
# Architecture:
#
#   AWS VPC (10.0.0.0/16)
#       ↕  HA VPN – 4 tunnels, BGP
#   GCP VPC 1 "hub"  (10.1.0.0/16)  ← VPN terminates here
#       ↕  GCP VPC Peering (exports custom/BGP routes)
#   GCP VPC 2 "spoke" (10.2.0.0/16) ← Debian + nginx lives here
#
# Traffic path: AWS → HA VPN → GCP VPC1 → Peering → GCP VPC2 → nginx
# ─────────────────────────────────────────────────────────────────────────────

# ─── AWS VPC ─────────────────────────────────────────────────────────────────

module "aws_vpc" {
  source = "./modules/aws-vpc"

  vpc_name    = var.aws_vpc_name
  vpc_cidr    = var.aws_vpc_cidr
  subnet_cidr = var.aws_vpc_subnet_cidr
  subnet_az   = var.aws_vpc_subnet_az
}

# ─── GCP VPC 1 — Hub (VPN endpoint) ─────────────────────────────────────────

module "gcp_vpc1" {
  source = "./modules/gcp-vpc"

  network_name = var.gcp_vpc1_name
  subnet_name  = var.gcp_vpc1_subnet_name
  subnet_cidr  = var.gcp_vpc1_subnet_cidr
  region       = var.gcp_region
}

# ─── GCP VPC 2 — Spoke (nginx) ───────────────────────────────────────────────

module "gcp_vpc2" {
  source = "./modules/gcp-vpc"

  network_name = var.gcp_vpc2_name
  subnet_name  = var.gcp_vpc2_subnet_name
  subnet_cidr  = var.gcp_vpc2_subnet_cidr
  region       = var.gcp_region
}

# ─── GCP VPC Peering: hub ↔ spoke ────────────────────────────────────────────
# export_custom_routes_from_hub = true ensures that AWS CIDR routes learned via
# BGP on the hub are propagated to the spoke VPC, enabling AWS → nginx traffic.

module "gcp_vpc_peering" {
  source = "./modules/gcp-vpc-peering"

  peering_name               = var.gcp_peering_name
  network1_self_link         = module.gcp_vpc1.network_self_link
  network2_self_link         = module.gcp_vpc2.network_self_link
  export_custom_routes_from_hub = true
}

# ─── HA VPN: AWS ↔ GCP VPC 1 ────────────────────────────────────────────────
# The spoke VPC 2 subnet is also advertised to AWS via BGP so that AWS can
# route directly to the nginx instance through the VPN + peering path.

module "ha_vpn" {
  source = "./modules/aws-gcp-ha-vpn"

  name               = var.vpn_name
  gcp_region         = var.gcp_region
  gcp_network_id     = module.gcp_vpc1.network_id
  gcp_bgp_asn        = var.gcp_bgp_asn
  gcp_advertised_cidrs = [var.gcp_vpc2_subnet_cidr]

  aws_vpc_id         = module.aws_vpc.vpc_id
  aws_route_table_id = module.aws_vpc.main_route_table_id
  aws_bgp_asn        = var.aws_bgp_asn

  psk1 = var.vpn_psk1
  psk2 = var.vpn_psk2
  psk3 = var.vpn_psk3
  psk4 = var.vpn_psk4
}

# ─── GCP Firewall: VPC 1 (Hub) ───────────────────────────────────────────────

# Allow all traffic from the AWS VPC into the hub VPC (for routing/transit)
resource "google_compute_firewall" "hub_allow_from_aws" {
  name    = "${var.gcp_vpc1_name}-allow-from-aws"
  network = module.gcp_vpc1.network_self_link

  direction = "INGRESS"
  priority  = 1000

  allow {
    protocol = "all"
  }

  source_ranges = [var.aws_vpc_cidr]
}

# Allow GCP health checks (required for load balancers / VPN health probes)
resource "google_compute_firewall" "hub_allow_health_checks" {
  name    = "${var.gcp_vpc1_name}-allow-health-checks"
  network = module.gcp_vpc1.network_self_link

  direction = "INGRESS"
  priority  = 1000

  allow {
    protocol = "tcp"
  }

  source_ranges = ["35.191.0.0/16", "130.211.0.0/22"]
}

# ─── GCP Firewall: VPC 2 (Spoke / nginx) ─────────────────────────────────────

# Allow HTTP from the hub VPC subnet (carries traffic arriving from AWS via VPN)
resource "google_compute_firewall" "spoke_allow_http_from_hub" {
  name    = "${var.gcp_vpc2_name}-allow-http-from-hub"
  network = module.gcp_vpc2.network_self_link

  direction = "INGRESS"
  priority  = 1000

  allow {
    protocol = "tcp"
    ports    = ["80", "443"]
  }

  # Traffic from AWS arrives via the hub VPC; allow both hub subnet and AWS CIDR
  source_ranges = [var.gcp_vpc1_subnet_cidr, var.aws_vpc_cidr]
  target_tags   = [var.nginx_network_tag]
}

# Allow ICMP from hub VPC and AWS (for connectivity testing)
resource "google_compute_firewall" "spoke_allow_icmp" {
  name    = "${var.gcp_vpc2_name}-allow-icmp"
  network = module.gcp_vpc2.network_self_link

  direction = "INGRESS"
  priority  = 1000

  allow {
    protocol = "icmp"
  }

  source_ranges = [var.gcp_vpc1_subnet_cidr, var.aws_vpc_cidr]
  target_tags   = [var.nginx_network_tag]
}

# Allow SSH from IAP or operator-defined CIDRs
resource "google_compute_firewall" "spoke_allow_ssh" {
  name    = "${var.gcp_vpc2_name}-allow-ssh"
  network = module.gcp_vpc2.network_self_link

  direction = "INGRESS"
  priority  = 1000

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = var.allowed_ssh_cidrs
  target_tags   = [var.nginx_network_tag]
}

# ─── nginx Instance in GCP VPC 2 ─────────────────────────────────────────────

module "nginx_instance" {
  source = "./modules/gcp-compute"

  instance_name    = var.nginx_instance_name
  zone             = var.gcp_zone
  machine_type     = var.nginx_machine_type
  subnet_self_link = module.gcp_vpc2.subnet_self_link
  network_tags     = [var.nginx_network_tag]

  startup_script = <<-EOT
    #!/bin/bash
    apt-get update -y
    apt-get install -y nginx
    systemctl enable --now nginx
    # Write a simple status page so curl tests are easy to interpret
    echo "<h1>nginx on GCP VPC2 ($(hostname -I | awk '{print $1}'))</h1>" \
      > /var/www/html/index.html
  EOT

  # Cloud NAT lets the instance run apt-get without an external IP
  enable_nat_gateway = true
  region             = var.gcp_region
  network_id         = module.gcp_vpc2.network_id
}

# ─── AWS Test Instance (Debian + nginx) ──────────────────────────────────────
# Private IP only. SSH via EC2 Instance Connect Endpoint (no bastion required).
# Use: aws ec2-instance-connect ssh --instance-id <id>

module "aws_test_instance" {
  source = "./modules/aws-ec2"

  instance_name = var.aws_test_instance_name
  instance_type = var.aws_test_instance_type
  vpc_id        = module.aws_vpc.vpc_id
  vpc_cidr      = module.aws_vpc.vpc_cidr
  subnet_id     = module.aws_vpc.subnet_id

  # Allow HTTP and ICMP from both GCP VPCs so the instance can be reached
  # from the nginx VM in GCP VPC 2 and from the hub VPC 1
  allowed_ingress_cidrs = [var.gcp_vpc1_subnet_cidr, var.gcp_vpc2_subnet_cidr]
}
