output "instance_name" {
  description = "Name of the Pritunl VM in the active workspace."
  value       = google_compute_instance.pritunl_vpn.name
}

output "instance_id" {
  description = "ID of the Pritunl VM in the active workspace."
  value       = google_compute_instance.pritunl_vpn.id
}

output "instance_zone" {
  description = "Zone of the Pritunl VM in the active workspace."
  value       = google_compute_instance.pritunl_vpn.zone
}

output "internal_ip" {
  description = "Internal IP address assigned to the Pritunl VM."
  value       = google_compute_instance.pritunl_vpn.network_interface[0].network_ip
}
