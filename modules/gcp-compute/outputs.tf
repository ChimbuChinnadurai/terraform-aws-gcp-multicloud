output "instance_name" {
  description = "Instance name"
  value       = google_compute_instance.this.name
}

output "internal_ip" {
  description = "Internal (private) IP address of the instance"
  value       = google_compute_instance.this.network_interface[0].network_ip
}

output "self_link" {
  description = "Instance self link"
  value       = google_compute_instance.this.self_link
}
