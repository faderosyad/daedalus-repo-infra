output "instance_name" {
  description = "Name of the HAProxy VM in the active workspace."
  value       = google_compute_instance.haproxy.name
}

output "instance_id" {
  description = "ID of the HAProxy VM in the active workspace."
  value       = google_compute_instance.haproxy.id
}

output "instance_zone" {
  description = "Zone of the HAProxy VM in the active workspace."
  value       = google_compute_instance.haproxy.zone
}

output "internal_ip" {
  description = "Internal IP address assigned to the HAProxy VM."
  value       = google_compute_instance.haproxy.network_interface[0].network_ip
}
