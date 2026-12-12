
output "workspace" {
  description = "Terraform workspace used to create these resources."
  value       = terraform.workspace
}

output "project_id" {
  description = "ID of the GCP project created for the active workspace."
  value       = google_project.project.project_id
}

output "project_number" {
  description = "Numeric project number assigned by Google Cloud."
  value       = google_project.project.number
}

output "project_name" {
  description = "Display name of the GCP project created for the active workspace."
  value       = google_project.project.name
}

output "vpc_name" {
  description = "Name of the VPC created for the active workspace."
  value       = google_compute_network.vpc.name
}

output "vpc_id" {
  description = "ID of the VPC created for the active workspace."
  value       = google_compute_network.vpc.id
}

output "vpc_self_link" {
  description = "Self link of the VPC created for the active workspace."
  value       = google_compute_network.vpc.self_link
}

output "subnet_name" {
  description = "Name of the subnet created for the active workspace."
  value       = google_compute_subnetwork.subnet.name
}

output "subnet_id" {
  description = "ID of the subnet created for the active workspace."
  value       = google_compute_subnetwork.subnet.id
}

output "subnet_self_link" {
  description = "Self link of the subnet created for the active workspace."
  value       = google_compute_subnetwork.subnet.self_link
}

output "subnet_cidr" {
  description = "IPv4 range assigned to the subnet in the active workspace."
  value       = google_compute_subnetwork.subnet.ip_cidr_range
}

output "subnet_region" {
  description = "Region of the subnet in the active workspace."
  value       = google_compute_subnetwork.subnet.region
}
