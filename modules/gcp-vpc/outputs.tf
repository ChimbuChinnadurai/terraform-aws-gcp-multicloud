output "network_id" {
  description = "GCP network resource ID"
  value       = google_compute_network.this.id
}

output "network_self_link" {
  description = "GCP network self link (used for peering, firewall, etc.)"
  value       = google_compute_network.this.self_link
}

output "network_name" {
  description = "GCP network name"
  value       = google_compute_network.this.name
}

output "subnet_id" {
  description = "GCP subnet resource ID"
  value       = google_compute_subnetwork.this.id
}

output "subnet_self_link" {
  description = "GCP subnet self link"
  value       = google_compute_subnetwork.this.self_link
}

output "subnet_name" {
  description = "GCP subnet name"
  value       = google_compute_subnetwork.this.name
}

output "subnet_cidr" {
  description = "GCP subnet CIDR"
  value       = google_compute_subnetwork.this.ip_cidr_range
}
