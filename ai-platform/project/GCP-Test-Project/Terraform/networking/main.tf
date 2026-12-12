resource "google_compute_network" "vpc" {
  project                 = var.project_id[terraform.workspace]
  name                    = "fade-codex-test-${terraform.workspace}"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "subnet" {
  depends_on    = [google_compute_network.vpc]
  project       = var.project_id[terraform.workspace]
  name          = "ai-subnet${terraform.workspace}"
  ip_cidr_range = var.subnet_cidr[terraform.workspace]
  region        = var.region
  network       = google_compute_network.vpc.id
}
