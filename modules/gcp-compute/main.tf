data "google_compute_image" "this" {
  family  = var.image_family
  project = var.image_project
}

resource "google_compute_instance" "this" {
  name         = var.instance_name
  machine_type = var.machine_type
  zone         = var.zone

  tags = var.network_tags

  boot_disk {
    initialize_params {
      image = data.google_compute_image.this.self_link
    }
  }

  network_interface {
    subnetwork = var.subnet_self_link
    # No access_config block → no external IP; outbound internet via Cloud NAT
  }

  metadata = {
    startup-script = var.startup_script
  }

  # Allow the startup script to finish before Terraform marks the instance ready
  metadata_startup_script = null

  lifecycle {
    ignore_changes = [metadata_startup_script]
  }
}

# ─── Optional Cloud NAT (for outbound internet without external IP) ───────────

resource "google_compute_router" "nat_router" {
  count   = var.enable_nat_gateway ? 1 : 0
  name    = "${var.instance_name}-nat-router"
  region  = var.region
  network = var.network_id
}

resource "google_compute_router_nat" "nat" {
  count                              = var.enable_nat_gateway ? 1 : 0
  name                               = "${var.instance_name}-nat"
  router                             = google_compute_router.nat_router[0].name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}
