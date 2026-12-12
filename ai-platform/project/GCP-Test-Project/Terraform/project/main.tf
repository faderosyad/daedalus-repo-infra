resource "google_project" "project" {
  project_id      = var.project_id[terraform.workspace]
  name            = var.project_name[terraform.workspace]
  billing_account = var.billing_account
  org_id          = var.org_id
  folder_id       = var.folder_id
}

resource "google_project_service" "compute" {
  depends_on = [google_project.project]

  project            = google_project.project.project_id
  service            = "compute.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "storage" {
  depends_on = [google_project.project]

  project            = google_project.project.project_id
  service            = "storage.googleapis.com"
  disable_on_destroy = false
}