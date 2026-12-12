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

resource "google_compute_network" "vpc" {
  depends_on = [google_project_service.compute]

  project                 = google_project.project.project_id
  name                    = "ai-test-${terraform.workspace}"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "subnet" {
  depends_on    = [google_compute_network.vpc]
  project       = google_project.project.project_id
  name          = "ai-subnet${terraform.workspace}"
  ip_cidr_range = var.subnet_cidr[terraform.workspace]
  region        = var.region
  network       = google_compute_network.vpc.id
}
