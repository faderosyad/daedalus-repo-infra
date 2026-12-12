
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
